require("dotenv").config();
const bcrypt = require("bcryptjs");
const sequelize = require("./db");
const { User, Skill, Session, Transaction, Review } = require("./models/index");

async function seed() {
  try {
    await sequelize.sync({ force: true }); // drops & recreates all tables
    console.log("✅ Tables reset");

    // ─── USERS ───────────────────────────────────────────────────
    const hash = await bcrypt.hash("password123", 12);

    const users = await User.bulkCreate([
      {
        name: "Ahmed Benali",
        email: "ahmed@swaptime.dz",
        password: hash,
        bio: "Software engineer with 5 years of experience. Passionate about teaching Python and web dev.",
        avatar: "https://i.pravatar.cc/150?img=1",
        timeBalance: 300,
        learningGoals: ["English", "UI Design"],
        rating: 4.8,
        reviewCount: 12,
        totalHoursTaught: 18,
        totalHoursLearned: 6,
      },
      {
        name: "Sara Meziane",
        email: "sara@swaptime.dz",
        password: hash,
        bio: "Graphic designer and UI/UX enthusiast. I love helping others learn design tools.",
        avatar: "https://i.pravatar.cc/150?img=5",
        timeBalance: 180,
        learningGoals: ["Python", "Data Analysis"],
        rating: 4.6,
        reviewCount: 8,
        totalHoursTaught: 10,
        totalHoursLearned: 4,
      },
      {
        name: "Yacine Tlemcani",
        email: "yacine@swaptime.dz",
        password: hash,
        bio: "English teacher and translator. Fluent in Arabic, French and English.",
        avatar: "https://i.pravatar.cc/150?img=3",
        timeBalance: 240,
        learningGoals: ["Flutter", "Mobile Dev"],
        rating: 4.9,
        reviewCount: 20,
        totalHoursTaught: 24,
        totalHoursLearned: 8,
      },
      {
        name: "Amira Khelil",
        email: "amira@swaptime.dz",
        password: hash,
        bio: "Data scientist and machine learning enthusiast. Currently working on NLP projects.",
        avatar: "https://i.pravatar.cc/150?img=9",
        timeBalance: 120,
        learningGoals: ["Graphic Design", "Photography"],
        rating: 4.5,
        reviewCount: 6,
        totalHoursTaught: 8,
        totalHoursLearned: 3,
      },
      {
        name: "Karim Hadj",
        email: "karim@swaptime.dz",
        password: hash,
        bio: "Flutter & mobile developer. I build cross-platform apps and love sharing knowledge.",
        avatar: "https://i.pravatar.cc/150?img=7",
        timeBalance: 90,
        learningGoals: ["Machine Learning", "English"],
        rating: 4.3,
        reviewCount: 5,
        totalHoursTaught: 6,
        totalHoursLearned: 5,
      },
      {
        name: "Nadia Boukra",
        email: "nadia@swaptime.dz",
        password: hash,
        bio: "Mathematics professor at university. I enjoy tutoring algebra, calculus and statistics.",
        avatar: "https://i.pravatar.cc/150?img=16",
        timeBalance: 200,
        learningGoals: ["Python", "Web Development"],
        rating: 4.7,
        reviewCount: 15,
        totalHoursTaught: 20,
        totalHoursLearned: 2,
      },
      {
        name: "Rafik Oussama",
        email: "rafik@swaptime.dz",
        password: hash,
        bio: "Photography hobbyist turned professional. I teach portrait, landscape and editing.",
        avatar: "https://i.pravatar.cc/150?img=11",
        timeBalance: 150,
        learningGoals: ["English", "Data Science"],
        rating: 4.4,
        reviewCount: 7,
        totalHoursTaught: 9,
        totalHoursLearned: 4,
      },
      {
        name: "Lina Saadi",
        email: "lina@swaptime.dz",
        password: hash,
        bio: "Full-stack developer specializing in React and Node.js. 3 years freelancing.",
        avatar: "https://i.pravatar.cc/150?img=20",
        timeBalance: 160,
        learningGoals: ["Photography", "French Literature"],
        rating: 4.6,
        reviewCount: 9,
        totalHoursTaught: 11,
        totalHoursLearned: 5,
      },
    ]);
    console.log(`✅ ${users.length} users created`);

    // ─── SKILLS ──────────────────────────────────────────────────
    await Skill.bulkCreate([
      // Ahmed
      {
        userId: users[0].id,
        name: "Python",
        category: "Tech",
        level: "Expert",
        description: "Python from basics to advanced OOP and data structures.",
      },
      {
        userId: users[0].id,
        name: "Django",
        category: "Tech",
        level: "Expert",
        description: "Full web apps with Django REST framework.",
      },
      {
        userId: users[0].id,
        name: "Git & GitHub",
        category: "Tech",
        level: "Intermediate",
        description: "Version control and open source workflows.",
      },
      // Sara
      {
        userId: users[1].id,
        name: "UI Design",
        category: "Design",
        level: "Expert",
        description: "Beautiful interfaces with Figma and Adobe XD.",
      },
      {
        userId: users[1].id,
        name: "Figma",
        category: "Design",
        level: "Expert",
        description: "Components, auto-layout, prototyping and design systems.",
      },
      {
        userId: users[1].id,
        name: "Canva",
        category: "Design",
        level: "Intermediate",
        description: "Quick graphics for social media and presentations.",
      },
      // Yacine
      {
        userId: users[2].id,
        name: "English",
        category: "Language",
        level: "Expert",
        description: "Conversational English, grammar, writing and IELTS prep.",
      },
      {
        userId: users[2].id,
        name: "French",
        category: "Language",
        level: "Expert",
        description: "French for beginners and intermediate learners.",
      },
      {
        userId: users[2].id,
        name: "Arabic Literature",
        category: "Language",
        level: "Intermediate",
        description: "Classical Arabic reading and comprehension.",
      },
      // Amira
      {
        userId: users[3].id,
        name: "Machine Learning",
        category: "Tech",
        level: "Expert",
        description: "Supervised/unsupervised learning and scikit-learn.",
      },
      {
        userId: users[3].id,
        name: "Data Analysis",
        category: "Tech",
        level: "Expert",
        description: "Pandas, NumPy and Matplotlib visualizations.",
      },
      {
        userId: users[3].id,
        name: "SQL",
        category: "Tech",
        level: "Intermediate",
        description: "Database design, complex queries and optimization.",
      },
      // Karim
      {
        userId: users[4].id,
        name: "Flutter",
        category: "Tech",
        level: "Expert",
        description: "Cross-platform mobile apps with Flutter and Dart.",
      },
      {
        userId: users[4].id,
        name: "Dart",
        category: "Tech",
        level: "Expert",
        description: "Dart language fundamentals and advanced patterns.",
      },
      {
        userId: users[4].id,
        name: "Firebase",
        category: "Tech",
        level: "Intermediate",
        description: "Auth, Firestore, and cloud functions.",
      },
      // Nadia
      {
        userId: users[5].id,
        name: "Mathematics",
        category: "Academic",
        level: "Expert",
        description:
          "Algebra, calculus, statistics from high school to university.",
      },
      {
        userId: users[5].id,
        name: "Statistics",
        category: "Academic",
        level: "Expert",
        description:
          "Descriptive and inferential statistics, hypothesis testing.",
      },
      // Rafik
      {
        userId: users[6].id,
        name: "Photography",
        category: "Creative",
        level: "Expert",
        description: "Portrait, landscape, street photography and composition.",
      },
      {
        userId: users[6].id,
        name: "Lightroom",
        category: "Creative",
        level: "Expert",
        description: "Photo editing, color grading and batch processing.",
      },
      {
        userId: users[6].id,
        name: "Photoshop",
        category: "Creative",
        level: "Intermediate",
        description: "Retouching, compositing and advanced editing.",
      },
      // Lina
      {
        userId: users[7].id,
        name: "React",
        category: "Tech",
        level: "Expert",
        description:
          "React hooks, context, Redux and modern frontend patterns.",
      },
      {
        userId: users[7].id,
        name: "Node.js",
        category: "Tech",
        level: "Expert",
        description: "REST APIs, Express, authentication and deployment.",
      },
      {
        userId: users[7].id,
        name: "JavaScript",
        category: "Tech",
        level: "Expert",
        description: "ES6+, async/await, closures and design patterns.",
      },
    ]);
    console.log("✅ Skills created");

    // ─── SESSIONS ────────────────────────────────────────────────
    const daysAgo = (d) => new Date(Date.now() - d * 86400000);
    const daysAhead = (d) => new Date(Date.now() + d * 86400000);

    const sessions = await Session.bulkCreate([
      {
        teacherId: users[0].id,
        learnerId: users[1].id,
        skill: "Python",
        durationHours: 1,
        scheduledAt: daysAgo(10),
        status: "completed",
        notes: "Python basics and data types.",
        creditsTransferred: 60,
        teacherReviewed: true,
        learnerReviewed: true,
      },
      {
        teacherId: users[2].id,
        learnerId: users[4].id,
        skill: "English",
        durationHours: 1.5,
        scheduledAt: daysAgo(7),
        status: "completed",
        notes: "Conversational English and pronunciation.",
        creditsTransferred: 90,
        teacherReviewed: true,
        learnerReviewed: true,
      },
      {
        teacherId: users[1].id,
        learnerId: users[0].id,
        skill: "UI Design",
        durationHours: 1,
        scheduledAt: daysAgo(5),
        status: "completed",
        notes: "Figma basics and component design.",
        creditsTransferred: 60,
        teacherReviewed: false,
        learnerReviewed: true,
      },
      {
        teacherId: users[3].id,
        learnerId: users[7].id,
        skill: "Machine Learning",
        durationHours: 2,
        scheduledAt: daysAgo(3),
        status: "completed",
        notes: "Linear regression and model evaluation.",
        creditsTransferred: 120,
        teacherReviewed: true,
        learnerReviewed: true,
      },
      {
        teacherId: users[5].id,
        learnerId: users[2].id,
        skill: "Statistics",
        durationHours: 1,
        scheduledAt: daysAgo(2),
        status: "completed",
        notes: "Hypothesis testing and p-values.",
        creditsTransferred: 60,
        teacherReviewed: true,
        learnerReviewed: false,
      },
      {
        teacherId: users[4].id,
        learnerId: users[3].id,
        skill: "Flutter",
        durationHours: 1.5,
        scheduledAt: daysAhead(2),
        status: "confirmed",
        notes: "First Flutter app with GetX.",
        creditsTransferred: 90,
        teacherReviewed: false,
        learnerReviewed: false,
      },
      {
        teacherId: users[6].id,
        learnerId: users[5].id,
        skill: "Photography",
        durationHours: 1,
        scheduledAt: daysAhead(3),
        status: "confirmed",
        notes: "Camera settings and composition.",
        creditsTransferred: 60,
        teacherReviewed: false,
        learnerReviewed: false,
      },
      {
        teacherId: users[7].id,
        learnerId: users[6].id,
        skill: "React",
        durationHours: 1,
        scheduledAt: daysAhead(5),
        status: "pending",
        notes: "React hooks deep dive.",
        creditsTransferred: 60,
        teacherReviewed: false,
        learnerReviewed: false,
      },
      {
        teacherId: users[0].id,
        learnerId: users[5].id,
        skill: "Django",
        durationHours: 2,
        scheduledAt: daysAhead(4),
        status: "pending",
        notes: "Building REST APIs with Django.",
        creditsTransferred: 120,
        teacherReviewed: false,
        learnerReviewed: false,
      },
      {
        teacherId: users[2].id,
        learnerId: users[7].id,
        skill: "French",
        durationHours: 1,
        scheduledAt: daysAgo(1),
        status: "cancelled",
        notes: "",
        creditsTransferred: 60,
        teacherReviewed: false,
        learnerReviewed: false,
      },
    ]);
    console.log(`✅ ${sessions.length} sessions created`);

    // ─── TRANSACTIONS ────────────────────────────────────────────
    await Transaction.bulkCreate([
      {
        userId: users[0].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[1].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[2].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[3].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[4].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[5].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[6].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[7].id,
        type: "credit",
        amount: 120,
        reason: "Welcome bonus — 2 free hours",
        sessionId: null,
        balanceAfter: 120,
      },
      {
        userId: users[0].id,
        type: "credit",
        amount: 60,
        reason: "Taught Python to Sara Meziane",
        sessionId: sessions[0].id,
        balanceAfter: 300,
      },
      {
        userId: users[1].id,
        type: "debit",
        amount: 60,
        reason: "Learned Python from Ahmed Benali",
        sessionId: sessions[0].id,
        balanceAfter: 180,
      },
      {
        userId: users[2].id,
        type: "credit",
        amount: 90,
        reason: "Taught English to Karim Hadj",
        sessionId: sessions[1].id,
        balanceAfter: 330,
      },
      {
        userId: users[4].id,
        type: "debit",
        amount: 90,
        reason: "Learned English from Yacine Tlemcani",
        sessionId: sessions[1].id,
        balanceAfter: 90,
      },
      {
        userId: users[1].id,
        type: "credit",
        amount: 60,
        reason: "Taught UI Design to Ahmed Benali",
        sessionId: sessions[2].id,
        balanceAfter: 240,
      },
      {
        userId: users[0].id,
        type: "debit",
        amount: 60,
        reason: "Learned UI Design from Sara Meziane",
        sessionId: sessions[2].id,
        balanceAfter: 240,
      },
      {
        userId: users[3].id,
        type: "credit",
        amount: 120,
        reason: "Taught Machine Learning to Lina Saadi",
        sessionId: sessions[3].id,
        balanceAfter: 240,
      },
      {
        userId: users[7].id,
        type: "debit",
        amount: 120,
        reason: "Learned Machine Learning from Amira Khelil",
        sessionId: sessions[3].id,
        balanceAfter: 40,
      },
      {
        userId: users[5].id,
        type: "credit",
        amount: 60,
        reason: "Taught Statistics to Yacine Tlemcani",
        sessionId: sessions[4].id,
        balanceAfter: 260,
      },
      {
        userId: users[2].id,
        type: "debit",
        amount: 60,
        reason: "Learned Statistics from Nadia Boukra",
        sessionId: sessions[4].id,
        balanceAfter: 270,
      },
    ]);
    console.log("✅ Transactions created");

    // ─── REVIEWS ─────────────────────────────────────────────────
    await Review.bulkCreate([
      {
        sessionId: sessions[0].id,
        reviewerId: users[1].id,
        revieweeId: users[0].id,
        rating: 5,
        comment: "Ahmed explains Python very clearly. Highly recommend!",
        role: "teacher",
      },
      {
        sessionId: sessions[0].id,
        reviewerId: users[0].id,
        revieweeId: users[1].id,
        rating: 5,
        comment: "Sara is very motivated and asks great questions.",
        role: "learner",
      },
      {
        sessionId: sessions[1].id,
        reviewerId: users[4].id,
        revieweeId: users[2].id,
        rating: 5,
        comment: "Best English teacher I have had. Very patient and clear.",
        role: "teacher",
      },
      {
        sessionId: sessions[1].id,
        reviewerId: users[2].id,
        revieweeId: users[4].id,
        rating: 4,
        comment: "Good learner, comes prepared.",
        role: "learner",
      },
      {
        sessionId: sessions[2].id,
        reviewerId: users[0].id,
        revieweeId: users[1].id,
        rating: 5,
        comment: "Sara made Figma feel so easy. Great session!",
        role: "teacher",
      },
      {
        sessionId: sessions[3].id,
        reviewerId: users[7].id,
        revieweeId: users[3].id,
        rating: 4,
        comment: "Very knowledgeable about ML. Would love a follow-up.",
        role: "teacher",
      },
      {
        sessionId: sessions[3].id,
        reviewerId: users[3].id,
        revieweeId: users[7].id,
        rating: 5,
        comment: "Lina has strong programming background, learning was fast.",
        role: "learner",
      },
      {
        sessionId: sessions[4].id,
        reviewerId: users[2].id,
        revieweeId: users[5].id,
        rating: 5,
        comment: "Nadia explained hypothesis testing better than my professor!",
        role: "teacher",
      },
    ]);
    console.log("✅ Reviews created");

    console.log("\n🎉 Database seeded successfully!");
    console.log("─────────────────────────────────────────");
    console.log("All accounts use password: password123");
    console.log("  ahmed@swaptime.dz   — Python / Django");
    console.log("  sara@swaptime.dz    — UI Design / Figma");
    console.log("  yacine@swaptime.dz  — English / French");
    console.log("  amira@swaptime.dz   — Machine Learning");
    console.log("  karim@swaptime.dz   — Flutter / Dart");
    console.log("  nadia@swaptime.dz   — Math / Statistics");
    console.log("  rafik@swaptime.dz   — Photography");
    console.log("  lina@swaptime.dz    — React / Node.js");
    console.log("─────────────────────────────────────────");
    process.exit(0);
  } catch (err) {
    console.error("❌ Seed failed:", err);
    process.exit(1);
  }
}

seed();
