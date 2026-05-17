'use client';
import { useState, useEffect } from 'react';

export default function MenuMaster() {
  const [menus, setMenus] = useState<any[]>([]);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All Categories');
  const [loading, setLoading] = useState(true);
  
  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [formData, setFormData] = useState({ name: '', category: 'Coffee', price: '', stock: 0 });

  const fetchMenus = async () => {
    try {
      const res = await fetch('http://localhost:3000/api/menu');
      const json = await res.json();
      if (json.success && json.data) {
        const dbMenus = json.data.map((m: any) => {
          let resolvedImage = m.image || `${m.name}.png`;
          const imgMap: any = {
            'English Breakfast': 'English Breakfast.jpg',
            'Jasmine Green Tea': 'Jasmine Green Tea.jpg',
            'Lychee Black Tea': 'Lychee Black Tea.jpg',
            'Hibiscus Berry Tea': 'Hibiscus Berry Tea.jpg',
            'Japanese Iced Coffee': 'Japanese Iced Coffee.jpg',
            'Cappuccino': 'cappucino.jpg',
            'Mocha': 'mocha.jpg',
            'Butter Croissant': 'Almond Croissant.png',
            'Matcha Cloud Latte': 'Ceremonial Matcha.png',
            'Cold Brew Citrus': 'Cold Brew.png',
          };
          if (imgMap[m.name]) resolvedImage = imgMap[m.name];
          
          return {
            id: `M${m.id}`,
            name: m.name,
            category: m.category === 'COFFEE' ? 'Coffee' : m.category === 'TEA' ? 'Tea' : 'Pastry',
            price: `Rp ${m.price.toLocaleString('id-ID')}`,
            stock: m.stock !== undefined ? m.stock : 25,
            available: m.available !== false,
            image: resolvedImage
          };
        });
        setMenus(dbMenus);
      }
      setLoading(false);
    } catch (err) {
      console.error('Failed to fetch menus from server', err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchMenus();
    const interval = setInterval(fetchMenus, 3000);
    return () => clearInterval(interval);
  }, []);

  const toggleAvailability = async (id: string) => {
    const rawId = id.startsWith('M') ? id.substring(1) : id;
    const item = menus.find(m => m.id === id);
    if (!item) return;
    try {
      const res = await fetch(`http://localhost:3000/api/menu/${rawId}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ available: !item.available })
      });
      if (res.ok) {
        fetchMenus();
      }
    } catch (err) {
      console.error(err);
    }
  };

  const deleteItem = async (id: string) => {
    if (!confirm('Are you sure you want to delete this menu item?')) return;
    const rawId = id.startsWith('M') ? id.substring(1) : id;
    try {
      const res = await fetch(`http://localhost:3000/api/menu/${rawId}`, {
        method: 'DELETE'
      });
      if (res.ok) {
        fetchMenus();
      }
    } catch (err) {
      console.error(err);
    }
  };

  const openModal = (menu?: any) => {
    if (menu) {
      setEditingId(menu.id);
      // Clean price formatted string to raw numeric representation
      const numericPrice = typeof menu.price === 'string' ? menu.price.replace(/[^0-9.-]+/g, "") : menu.price;
      setFormData({ name: menu.name, category: menu.category, price: numericPrice, stock: menu.stock });
    } else {
      setEditingId(null);
      setFormData({ name: '', category: 'Coffee', price: '', stock: 25 });
    }
    setIsModalOpen(true);
  };

  const saveItem = async () => {
    try {
      if (editingId) {
        const rawId = editingId.startsWith('M') ? editingId.substring(1) : editingId;
        const res = await fetch(`http://localhost:3000/api/menu/${rawId}`, {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            name: formData.name,
            category: formData.category,
            price: formData.price,
            stock: formData.stock
          })
        });
        if (res.ok) {
          fetchMenus();
        }
      } else {
        const res = await fetch(`http://localhost:3000/api/menu`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            name: formData.name,
            category: formData.category,
            price: formData.price,
            stock: formData.stock,
            available: Number(formData.stock) > 0
          })
        });
        if (res.ok) {
          fetchMenus();
        }
      }
    } catch (err) {
      console.error(err);
    }
    setIsModalOpen(false);
  };

  // Filter Logic
  const filteredMenus = menus.filter(m => {
    const matchesSearch = m.name.toLowerCase().includes(search.toLowerCase()) || m.category.toLowerCase().includes(search.toLowerCase());
    const matchesCategory = categoryFilter === 'All Categories' || m.category === categoryFilter;
    return matchesSearch && matchesCategory;
  });

  return (
    <div className="p-8 h-full flex flex-col relative">
      <div className="mb-6 flex justify-between items-end">
        <div>
          <h1 className="text-2xl font-serif font-bold text-cafe-dark">Menu Master</h1>
          <p className="text-gray-500 font-medium">Manage catalog, prices, and stock availability</p>
        </div>
        <button 
          onClick={() => openModal()}
          className="px-5 py-2.5 bg-cafe-dark text-white rounded-xl text-sm font-bold hover:bg-cafe-dark/90 shadow-lg shadow-cafe-dark/20 flex items-center transition"
        >
          <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 4v16m8-8H4"></path></svg>
          Add New Item
        </button>
      </div>

      <div className="bg-white rounded-3xl shadow-sm border border-cafe-border flex-1 flex flex-col overflow-hidden">
        {/* Toolbar */}
        <div className="p-6 border-b border-cafe-border flex justify-between items-center bg-cafe-surface/30">
          <div className="relative w-96">
            <input 
              type="text" 
              placeholder="Search by name or category..." 
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full bg-white border border-cafe-border rounded-xl pl-10 pr-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-cafe-accent transition" 
            />
            <svg className="w-5 h-5 absolute left-3 top-2.5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
          </div>
          <div className="flex space-x-3">
            <select 
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
              className="bg-white border border-cafe-border rounded-xl px-4 py-2 text-sm font-semibold text-cafe-dark focus:outline-none focus:ring-2 focus:ring-cafe-accent transition cursor-pointer"
            >
              <option>All Categories</option>
              <option>Coffee</option>
              <option>Tea</option>
              <option>Pastry</option>
            </select>
          </div>
        </div>

        {/* Table */}
        <div className="flex-1 overflow-auto">
          {loading ? (
            <div className="h-48 flex items-center justify-center text-cafe-accent font-bold animate-pulse">
              Loading Menu Master...
            </div>
          ) : (
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-white border-b border-cafe-border text-xs uppercase tracking-wider text-gray-500">
                  <th className="p-4 pl-8 font-bold">Item Name</th>
                  <th className="p-4 font-bold">Category</th>
                  <th className="p-4 font-bold">Price</th>
                  <th className="p-4 font-bold">Est. Stock</th>
                  <th className="p-4 font-bold">Status (App Visibility)</th>
                  <th className="p-4 pr-8 font-bold text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-cafe-border">
                {filteredMenus.length > 0 ? filteredMenus.map(menu => (
                  <tr key={menu.id} className="hover:bg-cafe-surface/20 transition group">
                    <td className="p-4 pl-8 flex items-center space-x-4">
                      <img 
                        src={`/images/${menu.image}`} 
                        alt={menu.name}
                        onError={(e) => {
                          (e.target as HTMLImageElement).src = '/images/cappucino.jpg';
                        }}
                        className="w-12 h-12 rounded-lg object-cover border border-gray-200 shadow-sm"
                      />
                      <div>
                        <p className="font-bold text-cafe-dark">{menu.name}</p>
                        <p className="text-xs text-gray-500 font-medium">ID: {menu.id}</p>
                      </div>
                    </td>
                    <td className="p-4 text-sm font-semibold text-gray-600">{menu.category}</td>
                    <td className="p-4 text-sm font-bold text-cafe-dark">{menu.price}</td>
                    <td className="p-4">
                      <span className={`text-sm font-bold px-2.5 py-1 rounded-md ${menu.stock > 10 ? 'bg-green-100 text-green-700' : menu.stock > 0 ? 'bg-orange-100 text-orange-700' : 'bg-red-100 text-red-700'}`}>
                        {menu.stock} left
                      </span>
                    </td>
                    <td className="p-4">
                      <label className="flex items-center cursor-pointer">
                        <div className="relative">
                          <input type="checkbox" className="sr-only" checked={menu.available} onChange={() => toggleAvailability(menu.id)} />
                          <div className={`block w-12 h-7 rounded-full transition ${menu.available ? 'bg-cafe-dark' : 'bg-gray-300'}`}></div>
                          <div className={`dot absolute left-1 top-1 w-5 h-5 rounded-full transition ${menu.available ? 'bg-white transform translate-x-5' : 'bg-white'}`}></div>
                        </div>
                        <span className={`ml-3 text-sm font-bold ${menu.available ? 'text-cafe-dark' : 'text-gray-400'}`}>
                          {menu.available ? 'Available' : 'Sold Out'}
                        </span>
                      </label>
                    </td>
                    <td className="p-4 pr-8 text-right opacity-0 group-hover:opacity-100 transition">
                      <button onClick={() => openModal(menu)} className="p-2 text-cafe-accent hover:bg-cafe-accent/10 rounded-lg transition mr-2">
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"></path></svg>
                      </button>
                      <button onClick={() => deleteItem(menu.id)} className="p-2 text-red-500 hover:bg-red-50 rounded-lg transition">
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>
                      </button>
                    </td>
                  </tr>
                )) : (
                  <tr>
                    <td colSpan={6} className="p-10 text-center text-gray-500 font-medium">
                      No items found matching "{search}"
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {/* Form Modal */}
      {isModalOpen && (
        <div className="absolute inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm rounded-3xl">
          <div className="bg-white p-8 rounded-3xl shadow-2xl w-full max-w-md border border-cafe-border">
            <h2 className="text-2xl font-serif font-bold text-cafe-dark mb-6">
              {editingId ? 'Edit Menu Item' : 'Add New Item'}
            </h2>
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-bold text-cafe-dark mb-1">Upload Photo</label>
                <div className="flex items-center space-x-4">
                  <div className="w-16 h-16 rounded-xl border-2 border-dashed border-gray-300 flex items-center justify-center bg-gray-50 text-gray-400 overflow-hidden">
                    {formData.image && formData.image !== 'Classic Tea.png' ? (
                      <img src={`/images/${formData.image}`} className="w-full h-full object-cover" />
                    ) : (
                      <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
                    )}
                  </div>
                  <input type="file" className="text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-cafe-accent/10 file:text-cafe-accent hover:file:bg-cafe-accent/20 cursor-pointer" />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-cafe-dark mb-1">Item Name</label>
                <input 
                  type="text" 
                  value={formData.name}
                  onChange={e => setFormData({...formData, name: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-cafe-dark mb-1">Category</label>
                <select 
                  value={formData.category}
                  onChange={e => setFormData({...formData, category: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                >
                  <option>Coffee</option>
                  <option>Tea</option>
                  <option>Pastry</option>
                </select>
              </div>
              <div className="flex space-x-4">
                <div className="flex-1">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Price</label>
                  <input 
                    type="text" 
                    value={formData.price}
                    onChange={e => setFormData({...formData, price: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  />
                </div>
                <div className="w-1/3">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Stock</label>
                  <input 
                    type="number" 
                    value={formData.stock}
                    onChange={e => setFormData({...formData, stock: parseInt(e.target.value) || 0})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  />
                </div>
              </div>
            </div>
            <div className="mt-8 flex justify-end space-x-3">
              <button 
                onClick={() => setIsModalOpen(false)}
                className="px-5 py-2.5 text-cafe-dark font-bold hover:bg-gray-100 rounded-xl transition"
              >
                Cancel
              </button>
              <button 
                onClick={saveItem}
                className="px-6 py-2.5 bg-cafe-dark text-white font-bold rounded-xl hover:bg-cafe-dark/90 shadow-lg transition"
              >
                Save Item
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
