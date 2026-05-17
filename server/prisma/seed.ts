import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  // 1. Delete all old transactional and relational records
  await prisma.orderItem.deleteMany();
  await prisma.order.deleteMany();
  await prisma.queue.deleteMany();
  await prisma.reservation.deleteMany();
  await prisma.cafeTable.deleteMany();
  await prisma.branch.deleteMany();
  await prisma.menu.deleteMany();
  await prisma.user.deleteMany();

  console.log('Database cleared completely.');

  // 2. Hash passwords
  const hashedPasswordAdmin = await bcrypt.hash('admin123', 10);
  const hashedPasswordCustomer = await bcrypt.hash('dash123', 10);

  // 3. Create constant admin and customer users
  const adminUser = await prisma.user.create({
    data: {
      name: 'Prema Admin',
      email: 'premaadmin@gmail.com',
      password: hashedPasswordAdmin,
      role: 'admin'
    }
  });

  const customerUser = await prisma.user.create({
    data: {
      name: 'Dasha',
      email: 'dash@gmail.com',
      password: hashedPasswordCustomer,
      role: 'customer'
    }
  });

  console.log('Users (Admin & Customer) seeded successfully.');

  // 4. Create menus
  await prisma.menu.createMany({
    data: [
      // SIGNATURE
      {
        name: 'Ceremonial Matcha',
        category: 'COFFEE',
        subCategory: 'SIGNATURE',
        price: 65000,
        image: 'Ceremonial Matcha.png',
      },
      {
        name: 'Double Origin Espresso',
        category: 'COFFEE',
        subCategory: 'SIGNATURE',
        price: 40000,
        image: 'Double Origin Espresso.png',
      },
      {
        name: 'Signature Oat Latte',
        category: 'COFFEE',
        subCategory: 'SIGNATURE',
        price: 55000,
        image: 'Signature Oat Latte.png',
      },

      // ESPRESSO BASED
      {
        name: 'Americano',
        category: 'COFFEE',
        subCategory: 'ESPRESSO_BASED',
        price: 22000,
      },
      {
        name: 'Cappuccino',
        category: 'COFFEE',
        subCategory: 'ESPRESSO_BASED',
        price: 30000,
      },
      {
        name: 'Cafe Latte',
        category: 'COFFEE',
        subCategory: 'ESPRESSO_BASED',
        price: 32000,
      },
      {
        name: 'Mocha',
        category: 'COFFEE',
        subCategory: 'ESPRESSO_BASED',
        price: 34000,
      },
      {
        name: 'Caramel Macchiato',
        category: 'COFFEE',
        subCategory: 'ESPRESSO_BASED',
        price: 36000,
      },

      // MANUAL BREW
      {
        name: 'V60 House Blend',
        category: 'COFFEE',
        subCategory: 'MANUAL_BREW',
        price: 33000,
      },
      {
        name: 'Japanese Iced Coffee',
        category: 'COFFEE',
        subCategory: 'MANUAL_BREW',
        price: 35000,
      },
      {
        name: 'Cold Brew Citrus',
        category: 'COFFEE',
        subCategory: 'MANUAL_BREW',
        price: 34000,
      },

      // CLASSIC TEA
      {
        name: 'Earl Grey',
        category: 'TEA',
        subCategory: 'CLASSIC_TEA',
        price: 24000,
      },
      {
        name: 'English Breakfast',
        category: 'TEA',
        subCategory: 'CLASSIC_TEA',
        price: 24000,
      },
      {
        name: 'Jasmine Green Tea',
        category: 'TEA',
        subCategory: 'CLASSIC_TEA',
        price: 26000,
      },

      // MODERN TEA
      {
        name: 'Peach Tea Sparkling',
        category: 'TEA',
        subCategory: 'MODERN_TEA',
        price: 32000,
      },
      {
        name: 'Lychee Black Tea',
        category: 'TEA',
        subCategory: 'MODERN_TEA',
        price: 30000,
      },
      {
        name: 'Matcha Cloud Latte',
        category: 'TEA',
        subCategory: 'MODERN_TEA',
        price: 36000,
      },

      // REFRESHERS
      {
        name: 'Lemon Mint Tea',
        category: 'TEA',
        subCategory: 'REFRESHERS',
        price: 28000,
      },
      {
        name: 'Hibiscus Berry Tea',
        category: 'TEA',
        subCategory: 'REFRESHERS',
        price: 30000,
      },

      // SWEET PASTRY
      {
        name: 'Butter Croissant',
        category: 'PASTRY',
        subCategory: 'SWEET_PASTRY',
        price: 28000,
      },
      {
        name: 'Almond Croissant',
        category: 'PASTRY',
        subCategory: 'SWEET_PASTRY',
        price: 32000,
      },
      {
        name: 'Pain au Chocolat',
        category: 'PASTRY',
        subCategory: 'SWEET_PASTRY',
        price: 34000,
      },
      {
        name: 'Cinnamon Roll',
        category: 'PASTRY',
        subCategory: 'SWEET_PASTRY',
        price: 30000,
      },

      // DESSERT
      {
        name: 'Basque Cheesecake',
        category: 'PASTRY',
        subCategory: 'DESSERT',
        price: 42000,
      },
      {
        name: 'Tiramisu Cup',
        category: 'PASTRY',
        subCategory: 'DESSERT',
        price: 38000,
      },
      {
        name: 'Matcha Choux',
        category: 'PASTRY',
        subCategory: 'DESSERT',
        price: 36000,
      },
    ],
  });

  console.log('Menus seeded successfully.');

  // 5. Create branches
  const branch1 = await prisma.branch.create({
    data: { name: 'CafeQ Kemang', location: 'Jakarta Selatan' }
  });
  const branch2 = await prisma.branch.create({
    data: { name: 'CafeQ Sudirman', location: 'Jakarta Pusat' }
  });
  const branch3 = await prisma.branch.create({
    data: { name: 'CafeQ Dago', location: 'Bandung' }
  });

  console.log('Branches seeded successfully.');

  // 6. Create tables linked to branches (all set to available status for fresh start!)
  await prisma.cafeTable.createMany({
    data: [
      // Branch 1 (Kemang) - Indoor Area (Tables 1-8)
      { number: 1, capacity: 2, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 2, capacity: 4, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 3, capacity: 2, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 4, capacity: 6, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 5, capacity: 4, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 6, capacity: 2, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 7, capacity: 4, area: 'Indoor', status: 'available', branchId: branch1.id },
      { number: 8, capacity: 2, area: 'Indoor', status: 'available', branchId: branch1.id },

      // Branch 1 (Kemang) - Outdoor Area (Tables 9-14)
      { number: 9, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch1.id },
      { number: 10, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch1.id },
      { number: 11, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch1.id },
      { number: 12, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch1.id }, 
      { number: 13, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch1.id },
      { number: 14, capacity: 6, area: 'Outdoor', status: 'available', branchId: branch1.id },

      // Branch 1 (Kemang) - Smoking Area (Tables 15-18)
      { number: 15, capacity: 2, area: 'Smoking', status: 'available', branchId: branch1.id },
      { number: 16, capacity: 4, area: 'Smoking', status: 'available', branchId: branch1.id },
      { number: 17, capacity: 2, area: 'Smoking', status: 'available', branchId: branch1.id },
      { number: 18, capacity: 4, area: 'Smoking', status: 'available', branchId: branch1.id },

      // Branch 2 (Sudirman) - Indoor Area (Tables 19-26)
      { number: 19, capacity: 2, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 20, capacity: 4, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 21, capacity: 2, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 22, capacity: 6, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 23, capacity: 4, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 24, capacity: 2, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 25, capacity: 4, area: 'Indoor', status: 'available', branchId: branch2.id },
      { number: 26, capacity: 2, area: 'Indoor', status: 'available', branchId: branch2.id },

      // Branch 2 (Sudirman) - Outdoor Area (Tables 27-32)
      { number: 27, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch2.id },
      { number: 28, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch2.id },
      { number: 29, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch2.id },
      { number: 30, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch2.id }, 
      { number: 31, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch2.id },
      { number: 32, capacity: 6, area: 'Outdoor', status: 'available', branchId: branch2.id },

      // Branch 2 (Sudirman) - Smoking Area (Tables 33-36)
      { number: 33, capacity: 2, area: 'Smoking', status: 'available', branchId: branch2.id },
      { number: 34, capacity: 4, area: 'Smoking', status: 'available', branchId: branch2.id },
      { number: 35, capacity: 2, area: 'Smoking', status: 'available', branchId: branch2.id },
      { number: 36, capacity: 4, area: 'Smoking', status: 'available', branchId: branch2.id },

      // Branch 3 (Dago) - Indoor Area (Tables 37-44)
      { number: 37, capacity: 2, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 38, capacity: 4, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 39, capacity: 2, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 40, capacity: 6, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 41, capacity: 4, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 42, capacity: 2, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 43, capacity: 4, area: 'Indoor', status: 'available', branchId: branch3.id },
      { number: 44, capacity: 2, area: 'Indoor', status: 'available', branchId: branch3.id },

      // Branch 3 (Dago) - Outdoor Area (Tables 45-50)
      { number: 45, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch3.id },
      { number: 46, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch3.id },
      { number: 47, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch3.id },
      { number: 48, capacity: 4, area: 'Outdoor', status: 'available', branchId: branch3.id }, 
      { number: 49, capacity: 2, area: 'Outdoor', status: 'available', branchId: branch3.id },
      { number: 50, capacity: 6, area: 'Outdoor', status: 'available', branchId: branch3.id },

      // Branch 3 (Dago) - Smoking Area (Tables 51-54)
      { number: 51, capacity: 2, area: 'Smoking', status: 'available', branchId: branch3.id },
      { number: 52, capacity: 4, area: 'Smoking', status: 'available', branchId: branch3.id },
      { number: 53, capacity: 2, area: 'Smoking', status: 'available', branchId: branch3.id },
      { number: 54, capacity: 4, area: 'Smoking', status: 'available', branchId: branch3.id },
    ],
  });

  console.log('Tables seeded successfully.');
  console.log('Seed success - Database fully prepared for dynamic branch interactions.');
}

main()
  .catch((e) => {
    console.error(e);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });