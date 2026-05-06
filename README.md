# SwapTime - Time Banking Platform

Exchange skills using time credits instead of money.

## Features
- 🔐 Authentication with JWT
- 👤 User profiles with skills
- 🔍 Search teachers by skill/category
- 📅 Book 1-on-1 learning sessions
- 💰 Time wallet (earn by teaching, spend by learning)
- ⭐ Reviews and ratings system
- 📱 Responsive design

## Tech Stack
- **Frontend**: Flutter + GetX
- **Backend**: Node.js + Express + Sequelize
- **Database**: MySQL

## Getting Started

### Prerequisites
- Flutter SDK
- Node.js
- MySQL

### Installation

1. Clone the repository
\`\`\`bash
git clone https://github.com/yourusername/swaptime_app.git
cd swaptime_app
\`\`\`

2. Install Flutter dependencies
\`\`\`bash
flutter pub get
\`\`\`

3. Configure backend
\`\`\`bash
cd backend
npm install
cp .env.example .env
# Update .env with your database credentials
\`\`\`

4. Run the app
\`\`\`bash
flutter run
\`\`\`

## Environment Setup

Update `lib/utils/constants.dart` with your backend IP:
\`\`\`dart
static const String baseUrl = 'http://YOUR_IP:3000/api';
\`\`\`

## License
MIT
