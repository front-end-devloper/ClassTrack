const {onCall, HttpsError} = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

const QUIZ_QUESTIONS = [
  {
    question: "What protocol is used by HTTP?",
    options: ["TCP", "UDP", "ICMP", "ARP"],
    answer: "TCP",
  },
  {
    question: "Which of these is a Firebase product?",
    options: ["Firestore", "MySQL", "Redis", "MongoDB"],
    answer: "Firestore",
  },
  {
    question: "Which widget is used to display a scrollable list in Flutter?",
    options: ["ListView", "Container", "Row", "TextField"],
    answer: "ListView",
  },
  {
    question: "Which mobile platform does Flutter primarily target?",
    options: ["Android and iOS", "Windows only", "Linux only", "Mac only"],
    answer: "Android and iOS",
  },
  {
    question: "What does GPS stand for?",
    options: [
      "General Positioning System",
      "Global Positioning System",
      "Global Positioning Satellite",
      "General Packet Service",
    ],
    answer: "Global Positioning System",
  },
];

/**
 * Converts degrees to radians.
 * @param {number} deg Angle in degrees.
 * @return {number} Angle in radians.
 */
function toRadians(deg) {
  return (deg * Math.PI) / 180;
}

/**
 * Calculates distance in meters between two latitude/longitude points.
 * @param {number} lat1 First latitude.
 * @param {number} lon1 First longitude.
 * @param {number} lat2 Second latitude.
 * @param {number} lon2 Second longitude.
 * @return {number} Distance in meters.
 */
function calculateDistance(lat1, lon1, lat2, lon2) {
  const earthRadius = 6371000;
  const dLat = toRadians(lat2 - lat1);
  const dLon = toRadians(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRadians(lat1)) *
      Math.cos(toRadians(lat2)) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadius * c;
}

/**
 * Normalizes quiz answers from a map or array.
 * @param {*} rawAnswers Raw submitted answer value.
 * @return {Object} Normalized answers keyed by question index.
 */
function normalizeAnswers(rawAnswers) {
  if (!rawAnswers) return {};

  if (typeof rawAnswers === "object" && !Array.isArray(rawAnswers)) {
    return rawAnswers;
  }

  if (Array.isArray(rawAnswers)) {
    return rawAnswers.reduce((acc, item, index) => {
      if (item && typeof item === "object") {
        acc[String(index)] = item.answer || item.value || item.selected || "";
      } else {
        acc[String(index)] = item;
      }
      return acc;
    }, {});
  }

  return {};
}

exports.createAttendanceSession = onCall(async (request) => {
  const uid = request.auth ? request.auth.uid : null;

  if (!uid) {
    throw new HttpsError("unauthenticated", "Please log in first.");
  }


  const data = request.data || {};
  const classID = data.classID;
  const mode = data.mode;
  const latitude = Number(data.latitude);
  const longitude = Number(data.longitude);
  const radius = Number(data.radius);

  if (
    !classID ||
    !["punch_in", "quiz"].includes(mode) ||
    !Number.isFinite(latitude) ||
    !Number.isFinite(longitude) ||
    !Number.isFinite(radius) ||
    radius < 0
  ) {
    throw new HttpsError("invalid-argument", "Invalid session data.");
  }

  const userDoc = await db.collection("users").doc(uid).get();
  const classDoc = await db.collection("classes").doc(classID).get();

  if (!userDoc.exists || userDoc.data().role !== "teacher") {
    throw new HttpsError(
        "permission-denied",
        "Only teachers can create sessions.",
    );
  }

  if (!classDoc.exists || classDoc.data().teacherID !== uid) {
    throw new HttpsError("permission-denied", "You do not own this class.");
  }

  const submittedQuestions = Array.isArray(data.quizQuestions) ?
    data.quizQuestions :
    [];
  const questions =
    mode === "quiz" ?
      submittedQuestions.length ?
        submittedQuestions :
        QUIZ_QUESTIONS :
      [];
  const publicQuestions = questions.map((item) => ({
    question: item.question,
    options: item.options,
  }));
  const answers = questions.map((item) => item.answer);

  if (
    questions.some(
        (item) =>
          typeof item.question !== "string" ||
        !Array.isArray(item.options) ||
        typeof item.answer !== "string",
    )
  ) {
    throw new HttpsError("invalid-argument", "Invalid quiz questions.");
  }

  const now = admin.firestore.Timestamp.now();
  const expiry = admin.firestore.Timestamp.fromMillis(
      now.toMillis() + 2 * 60 * 1000,
  );
  const sessionRef = db.collection("attendance_sessions").doc();

  await db.runTransaction(async (transaction) => {
    transaction.set(sessionRef, {
      classID,
      teacherID: uid,
      mode,
      latitude,
      longitude,
      radius,
      startTime: now,
      expiryTime: expiry,
      status: "active",
      quizQuestions: publicQuestions,
    });

    if (mode === "quiz") {
      transaction.set(
          db.collection("attendance_quiz_answers").doc(sessionRef.id),
          {answers},
      );
    }
  });

  return {
    sessionID: sessionRef.id,
    startTimeMs: now.toMillis(),
    expiryTimeMs: expiry.toMillis(),
  };
});

exports.joinClass = onCall(async (request) => {
  const uid = request.auth ? request.auth.uid : null;

  if (!uid) {
    throw new HttpsError("unauthenticated", "Please log in first.");
  }

  const joinCode = request.data ? request.data.joinCode : null;

  if (typeof joinCode !== "string" || !/^[A-Z2-9]{10}$/.test(joinCode)) {
    throw new HttpsError("invalid-argument", "Invalid joining code.");
  }

  const userDoc = await db.collection("users").doc(uid).get();

  if (!userDoc.exists) {
    throw new HttpsError("not-found", "User profile not found.");
  }

  const userData = userDoc.data();

  if (!userData || userData.role !== "student") {
    throw new HttpsError(
        "permission-denied",
        "Only students can join classes.",
    );
  }

  const snapshot = await db
      .collection("classes")
      .where("joinCode", "==", joinCode)
      .limit(2)
      .get();

  if (snapshot.empty) {
    throw new HttpsError(
        "not-found",
        "Class not found. Check your joining code.",
    );
  }

  if (snapshot.size !== 1) {
    throw new HttpsError(
        "failed-precondition",
        "Multiple classes use this joining code.",
    );
  }

  const classDoc = snapshot.docs[0];
  const enrollmentId = `${classDoc.id}_${uid}`;
  const enrollmentRef = db.collection("enrollments").doc(enrollmentId);

  const result = await db.runTransaction(async (transaction) => {
    const existing = await transaction.get(enrollmentRef);

    if (existing.exists) {
      return {
        alreadyJoined: true,
        classID: classDoc.id,
        className: classDoc.data().name,
      };
    }

    transaction.create(enrollmentRef, {
      classID: classDoc.id,
      studentID: uid,
      joinedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      alreadyJoined: false,
      classID: classDoc.id,
      className: classDoc.data().name,
    };
  });

  return result;
});

exports.submitAttendance = onCall(async (request) => {
  const uid = request.auth ? request.auth.uid : null;

  if (!uid) {
    throw new HttpsError("unauthenticated", "Please log in first.");
  }

  const sessionID = request.data && request.data.sessionID;
  const latitude = Number(request.data && request.data.latitude);
  const longitude = Number(request.data && request.data.longitude);

  if (!sessionID || Number.isNaN(latitude) || Number.isNaN(longitude)) {
    throw new HttpsError("invalid-argument", "Missing attendance data.");
  }

  const sessionDoc = await db
      .collection("attendance_sessions")
      .doc(sessionID)
      .get();

  if (!sessionDoc.exists || !sessionDoc.data()) {
    throw new HttpsError("not-found", "Attendance session not found.");
  }

  const session = sessionDoc.data();
  const now = Date.now();
  const expiryMs =
    session.expiryTime && session.expiryTime.toDate ?
      session.expiryTime.toDate().getTime() :
      new Date(session.expiryTime).getTime();

  if (session.status !== "active") {
    return {
      accepted: false,
      message: "This attendance session is no longer active.",
    };
  }

  if (now >= expiryMs) {
    return {
      accepted: false,
      message: "This attendance session has expired.",
    };
  }

  const enrollmentSnapshot = await db
      .collection("enrollments")
      .where("classID", "==", session.classID)
      .where("studentID", "==", uid)
      .limit(1)
      .get();

  if (enrollmentSnapshot.empty) {
    return {
      accepted: false,
      message: "You are not enrolled in this class.",
    };
  }

  const existingRecord = await db
      .collection("attendance_records")
      .where("sessionID", "==", sessionID)
      .where("studentID", "==", uid)
      .limit(1)
      .get();

  if (!existingRecord.empty) {
    return {
      accepted: false,
      message: "You have already submitted attendance for this session.",
    };
  }

  const teacherLat = Number(session.latitude);
  const teacherLng = Number(session.longitude);
  const radius = Number(session.radius);
  const distance = calculateDistance(
      latitude,
      longitude,
      teacherLat,
      teacherLng,
  );
  const withinRadius = distance <= radius;

  const mode = session.mode || "punch_in";
  const isQuizMode = mode === "quiz";
  const rawAnswers = isQuizMode ?
    normalizeAnswers(request.data && request.data.answers) :
    {};
  const publicQuestions = Array.isArray(session.quizQuestions) ?
    session.quizQuestions :
    [];
  const answerDoc = isQuizMode ?
    await db.collection("attendance_quiz_answers").doc(sessionID).get() :
    null;
  const privateAnswers =
    answerDoc && answerDoc.exists && Array.isArray(answerDoc.data().answers) ?
      answerDoc.data().answers :
      [];
  const sessionQuestions = publicQuestions.length ?
    publicQuestions.map((item, index) => ({
      ...item,
      answer: privateAnswers[index],
    })) :
    QUIZ_QUESTIONS;
  const answeredAllQuestions =
    Object.keys(rawAnswers).length === sessionQuestions.length &&
    sessionQuestions.every((item, index) =>
      Object.prototype.hasOwnProperty.call(rawAnswers, String(index)),
    );

  let score = 0;

  if (isQuizMode) {
    if (!answeredAllQuestions) {
      return {
        accepted: false,
        message: "Please answer all quiz questions before submitting.",
      };
    }

    score = sessionQuestions.reduce((total, item, index) => {
      const answer = String(rawAnswers[String(index)] || "");
      return total + (answer === item.answer ? 1 : 0);
    }, 0);
  }

  const accepted = withinRadius && (!isQuizMode || answeredAllQuestions);
  const status = accepted ? "present" : "rejected";

  await db.collection("attendance_records").add({
    sessionID,
    studentID: uid,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
    latitude,
    longitude,
    distance,
    status,
    quizScore: isQuizMode ? score : null,
    submitted: true,
    locationVerified: withinRadius,
  });

  return {
    accepted,
    message: accepted ?
      isQuizMode ?
        `Quiz submitted successfully. Score: ${score}/5.` :
        "Attendance accepted. You are within the allowed radius." :
      isQuizMode ?
        `Quiz rejected. You are outside the allowed radius. ` +
          `Score: ${score}/${sessionQuestions.length}.` :
        "Attendance rejected. You are outside the allowed radius.",
    status,
    distance,
    score: isQuizMode ? score : null,
  };
});
