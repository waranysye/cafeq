import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  const hashedPassword = await bcrypt.hash('prema123', 10);
  
  const admin = await prisma.user.upsert({
    where: { email: 'premaadmin@gmail.com' },
    update: {
      name: 'Prema',
      password: hashedPassword,
      role: 'ADMIN',
    },
    create: {
      name: 'Prema',
      email: 'premaadmin@gmail.com',
      password: hashedPassword,
      role: 'ADMIN',
    },
  });

  console.log('Admin user created:', admin.email);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
