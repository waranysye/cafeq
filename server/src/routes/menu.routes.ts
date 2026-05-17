import { Router } from 'express';
import { getMenus } from '../controllers/menu.controller';
import prisma from '../lib/prisma';

const router = Router();

router.get('/', getMenus);

// Add a new menu item
router.post('/', async (req, res) => {
  try {
    const { name, category, price, stock, available } = req.body;
    const cleanPrice = typeof price === 'string' ? parseFloat(price.replace(/[^0-9.-]+/g, "")) : Number(price);
    const newMenu = await prisma.menu.create({
      data: {
        name,
        category: category.toUpperCase(),
        subCategory: "SIGNATURE",
        price: cleanPrice || 35000,
        stock: stock !== undefined ? Number(stock) : 25,
        available: available !== false
      }
    });
    return res.status(201).json({ success: true, data: newMenu });
  } catch (error: any) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// Update a menu item
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { name, category, price, stock, available } = req.body;
    
    const updateData: any = {};
    if (name !== undefined) updateData.name = name;
    if (category !== undefined) updateData.category = category.toUpperCase();
    if (price !== undefined) {
      updateData.price = typeof price === 'string' ? parseFloat(price.replace(/[^0-9.-]+/g, "")) : Number(price);
    }
    if (stock !== undefined) {
      updateData.stock = Number(stock);
      updateData.available = Number(stock) > 0;
    }
    if (available !== undefined) {
      updateData.available = available;
      if (available === false) {
        updateData.stock = 0;
      } else if (available === true && (req.body.stock === undefined || req.body.stock === 0)) {
        updateData.stock = 25; // refilled
      }
    }

    const updatedMenu = await prisma.menu.update({
      where: { id: Number(id) },
      data: updateData
    });
    return res.json({ success: true, data: updatedMenu });
  } catch (error: any) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// Delete a menu item
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await prisma.menu.delete({
      where: { id: Number(id) }
    });
    return res.json({ success: true, message: 'Menu item deleted successfully' });
  } catch (error: any) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

export default router;