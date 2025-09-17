# ChefKitchen - Digital Culinary Community Platform

A blockchain-based platform built on Stacks that revolutionizes how chefs share cooking techniques, log their culinary creations, and build a thriving community through tokenized rewards.

## 🍳 Overview

ChefKitchen combines the passion of cooking with blockchain technology to create a decentralized platform where:
- **Chefs share cooking techniques** and get rewarded with CFT tokens
- **Culinary experiences are logged** with detailed dish information
- **Community reviews** help improve technique quality
- **Achievements are recognized** through milestone rewards
- **Skills progress** through a comprehensive leveling system

## 🎯 Key Features

### 👨‍🍳 Chef Profiles
- Customizable usernames and cuisine specializations
- Skill level progression (1-5) based on cooking performance
- Track dishes cooked, techniques shared, and total prep time
- Support for major cuisine types: French, Italian, Asian, Fusion, Pastry

### 📚 Cooking Techniques Library
- Comprehensive technique database with difficulty ratings
- Categories: Knife skills, Heat management, Sauces, Baking, Prep work
- Equipment requirements and time estimates
- Temperature specifications for precise cooking
- Community-driven usage tracking and ratings

### 📝 Dish Logging System
- Detailed cooking session records
- Performance metrics: taste rating, presentation scores
- Success/failure tracking for learning improvement
- Prep time and serving size documentation
- Personal cooking notes for future reference

### ⭐ Community Reviews
- 10-point rating system for techniques
- Clarity assessments (clear/ok/confusing)
- Fire voting system for outstanding reviews
- Anti-spam protection (one review per technique per chef)

### 🏆 Achievement System
- **cook-95**: Master Chef milestone (95+ dishes cooked)
- **teacher-18**: Technique Master milestone (18+ techniques shared)
- Milestone rewards: 8.4 CFT tokens per achievement

## 🪙 ChefKitchen Flavor Token (CFT)

### Token Economics
- **Symbol**: CFT
- **Decimals**: 6
- **Max Supply**: 51,000 CFT
- **Distribution**: Merit-based rewards only

### Reward Structure
- **Successful Dish**: 2.1 CFT tokens
- **Failed Dish**: 0.7 CFT tokens (learning encouragement)
- **Technique Sharing**: 3.5 CFT tokens
- **Milestone Achievement**: 8.4 CFT tokens

## 🔧 Technical Architecture

### Smart Contract Functions

#### Public Functions
- `add-cooking-technique`: Share new cooking methods with the community
- `log-dish`: Record cooking sessions with detailed metrics
- `write-review`: Provide feedback on cooking techniques
- `vote-fire`: Highlight exceptional reviews
- `update-cuisine-type`: Change culinary specialization
- `claim-milestone`: Unlock achievement rewards
- `update-username`: Personalize your chef identity

#### Read-Only Functions
- `get-chef-profile`: Retrieve chef statistics and information
- `get-cooking-technique`: Access technique details and ratings
- `get-dish-log`: View cooking session records
- `get-technique-review`: Read community feedback
- `get-milestone`: Check achievement status
- `get-balance`: View CFT token balance

### Data Structures

#### Chef Profile
```clarity
{
  username: (string-ascii 24),
  cuisine-type: (string-ascii 12),
  dishes-cooked: uint,
  techniques-shared: uint,
  skill-level: uint,
  total-prep-time: uint,
  join-date: uint
}
```

#### Cooking Technique
```clarity
{
  technique-name: (string-ascii 14),
  difficulty: (string-ascii 8),
  category: (string-ascii 10),
  equipment: (string-ascii 14),
  time-required: uint,
  temperature: uint,
  instructor: principal,
  usage-count: uint,
  average-rating: uint
}
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for interaction
- Basic understanding of Clarity smart contracts

### Installation
```bash
# Clone the repository
git clone https://github.com/your-org/chefkitchen-platform
cd chefkitchen-platform

# Install dependencies
clarinet install

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Examples

#### Share a Cooking Technique
```clarity
(contract-call? .chefkitchen add-cooking-technique 
  "French Roux" 
  "basic" 
  "sauce" 
  "Heavy Pan" 
  u15 
  u180)
```

#### Log a Cooking Session
```clarity
(contract-call? .chefkitchen log-dish
  u1
  "Beef Bourguignon"
  u240
  u160
  u4
  u5
  u4
  "Perfect flavor balance achieved"
  true)
```

#### Write a Review
```clarity
(contract-call? .chefkitchen write-review
  u1
  u9
  "Excellent technique, very clear steps"
  "clear")
```

## 🎮 Gamification Elements

### Skill Progression
- Skill level increases based on cooking performance
- Higher ratings contribute more to skill advancement
- Visual progression tracking through profile stats

### Community Engagement
- Fire voting system rewards quality reviews
- Technique usage tracking shows community impact
- Public profiles showcase culinary achievements

### Learning Incentives
- Failed dishes still earn partial rewards
- Comprehensive feedback system for improvement
- Progressive difficulty levels in technique library

## 🔒 Security Features

- **Owner-only administrative functions** with proper access control
- **Input validation** on all user-provided data
- **Duplicate prevention** for reviews and milestones
- **Supply cap protection** for token minting
- **Authorization checks** for sensitive operations

## 🎯 Use Cases

### For Home Cooks
- Learn new techniques from experienced chefs
- Track cooking progress and skill development
- Earn rewards for culinary experimentation
- Build a personal cooking achievement record

### For Professional Chefs
- Share expertise and build reputation
- Mentor the cooking community
- Earn tokens for knowledge contribution
- Showcase culinary skills and specializations

### For Culinary Students
- Access structured learning resources
- Practice with guided difficulty progression
- Receive community feedback and support
- Build portfolio of cooking experiences

## 🌟 Future Enhancements

- **Recipe NFTs**: Mint unique recipes as collectible assets
- **Live Cooking Sessions**: Real-time technique demonstrations
- **Ingredient Marketplace**: Token-based ingredient trading
- **Culinary Competitions**: Community cooking challenges
- **Mobile App Integration**: Seamless kitchen-to-blockchain experience

## 🤝 Contributing

We welcome contributions from the culinary and blockchain communities! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details on how to submit improvements, report issues, or suggest new features.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🍽️ Community

- **Discord**: Join our culinary community discussions
- **Twitter**: Follow @ChefKitchenDAO for updates
- **Blog**: Read about the latest platform developments

---

*ChefKitchen: Where blockchain meets the kitchen, and every dish tells a story.*
