require('dotenv').config();

const bcrypt = require('bcryptjs');
const prisma = require('./client');

async function provisionInitialAdministrator() {
  const name = process.env.INITIAL_ADMIN_NAME?.trim();
  const email = process.env.INITIAL_ADMIN_EMAIL?.trim().toLowerCase();
  const password = process.env.INITIAL_ADMIN_PASSWORD;

  if (!name || !email || !password) {
    console.log('Initial administrator provisioning skipped: required environment variables are missing.');
    return;
  }

  if (password.length < 12) {
    throw new Error('INITIAL_ADMIN_PASSWORD must be at least 12 characters.');
  }

  const existing = await prisma.adminUser.findFirst({
    where: { email },
  });

  if (existing) {
    console.log('Initial administrator provisioning skipped: administrator already exists.');
    return;
  }

  const passwordHash = await bcrypt.hash(password, 12);

  await prisma.adminUser.create({
    data: {
      name,
      email,
      passwordHash,
      isActive: true,
    },
  });

  console.log('Initial administrator provisioned safely.');
}

module.exports = provisionInitialAdministrator;

if (require.main === module) {
  provisionInitialAdministrator()
    .catch((error) => {
      console.error('Initial administrator provisioning failed:', error.message);
      process.exitCode = 1;
    })
    .finally(async () => {
      await prisma.$disconnect();
    });
}
