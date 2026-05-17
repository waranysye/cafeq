'use client';

import { useState, useEffect } from 'react';

interface Voucher {
  id: number;
  code: string;
  discount: number;
  maxUsesPerUser: number;
  description: string | null;
  active: boolean;
  createdAt: string;
}

export default function VoucherMasterPage() {
  const [vouchers, setVouchers] = useState<Voucher[]>([]);
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);

  // Form states
  const [code, setCode] = useState('');
  const [discount, setDiscount] = useState('');
  const [maxUses, setMaxUses] = useState(1);
  const [description, setDescription] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const fetchVouchers = async () => {
    try {
      setLoading(true);
      const res = await fetch('http://localhost:3000/api/vouchers');
      const json = await res.json();
      if (json.success && json.data) {
        setVouchers(json.data);
      }
    } catch (err) {
      console.error('Failed to fetch vouchers', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchVouchers();
  }, []);

  const handleAddVoucher = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    setSuccessMsg('');

    if (!code.trim() || !discount) {
      setErrorMsg('Voucher code and discount are required.');
      return;
    }

    try {
      const res = await fetch('http://localhost:3000/api/vouchers', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          code: code.trim(),
          discount: Number(discount),
          maxUsesPerUser: Number(maxUses),
          description: description.trim() || null
        })
      });

      const json = await res.json();

      if (json.success) {
        setSuccessMsg('Voucher successfully created!');
        setCode('');
        setDiscount('');
        setMaxUses(1);
        setDescription('');
        setTimeout(() => {
          setIsModalOpen(false);
          setSuccessMsg('');
          fetchVouchers();
        }, 1200);
      } else {
        setErrorMsg(json.message || 'Failed to create voucher.');
      }
    } catch (err) {
      setErrorMsg('Connection error. Please try again.');
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('Are you sure you want to delete/deactivate this voucher?')) return;

    try {
      const res = await fetch(`http://localhost:3000/api/vouchers/${id}`, {
        method: 'DELETE'
      });
      const json = await res.json();
      if (json.success) {
        fetchVouchers();
      }
    } catch (err) {
      console.error('Failed to delete voucher', err);
    }
  };

  return (
    <div className="p-8 max-w-7xl mx-auto space-y-8 animate-fade-in">
      {/* Page Header */}
      <div className="flex justify-between items-center">
        <div>
          <h2 className="text-3xl font-serif font-extrabold text-cafe-dark">Voucher Master</h2>
          <p className="text-gray-500 font-medium mt-1">Manage global promo discount codes for all branches</p>
        </div>
        <button
          onClick={() => setIsModalOpen(true)}
          className="flex items-center space-x-2 bg-cafe-dark hover:bg-cafe-dark/90 text-white px-6 py-3.5 rounded-xl font-semibold shadow-lg shadow-cafe-dark/15 transition cursor-pointer"
        >
          <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
          </svg>
          <span>Create Global Voucher</span>
        </button>
      </div>

      {/* Info Warning Alert */}
      <div className="bg-amber-50 border border-amber-200/60 rounded-2xl p-5 flex items-start space-x-4">
        <div className="bg-amber-100 p-2.5 rounded-xl text-amber-800">
          <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
          </svg>
        </div>
        <div>
          <h4 className="font-serif font-bold text-amber-900">Multi-Branch Sync Information</h4>
          <p className="text-sm text-amber-800/80 mt-1">
            All vouchers created here are automatically synchronized and available for claim/usage in **all branches** (Kemang, Dago, Sudirman, etc.). Each voucher validates limits per email/user account globally.
          </p>
        </div>
      </div>

      {/* Vouchers Grid */}
      {loading ? (
        <div className="flex justify-center items-center py-20">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-cafe-dark"></div>
        </div>
      ) : vouchers.length === 0 ? (
        <div className="text-center py-24 bg-white border border-cafe-border rounded-3xl p-8">
          <div className="w-16 h-16 bg-cafe-surface rounded-full flex items-center justify-center mx-auto mb-4 text-cafe-accent">
            <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M15 5v2m0 4v2m0 4v2M5 5a2 2 0 00-2 2v3a2 2 0 110 4v3a2 2 0 002 2h14a2 2 0 002-2v-3a2 2 0 110-4V7a2 2 0 00-2-2H5z"></path>
            </svg>
          </div>
          <h3 className="text-xl font-serif font-bold text-cafe-dark">No Vouchers Found</h3>
          <p className="text-gray-500 mt-2 max-w-sm mx-auto">Get started by creating your first global discount code voucher.</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {vouchers.map((voucher) => (
            <div
              key={voucher.id}
              className={`bg-white border rounded-3xl p-6 relative overflow-hidden transition hover:shadow-xl hover:shadow-cafe-dark/5 flex flex-col justify-between ${voucher.active ? 'border-cafe-border' : 'border-gray-200 bg-gray-50/50'}`}
            >
              {/* Ticket Jagged Edge Design */}
              <div className="absolute -left-3 top-1/2 -translate-y-1/2 w-6 h-6 rounded-full bg-cafe-surface border-r border-cafe-border"></div>
              <div className="absolute -right-3 top-1/2 -translate-y-1/2 w-6 h-6 rounded-full bg-cafe-surface border-l border-cafe-border"></div>

              <div>
                {/* Header Info */}
                <div className="flex justify-between items-start mb-4">
                  <span className={`text-xs font-bold px-3 py-1 rounded-full ${voucher.active ? 'bg-status-available text-status-available-text' : 'bg-gray-200 text-gray-600'}`}>
                    {voucher.active ? 'Active Code' : 'Deactivated'}
                  </span>
                  <button
                    onClick={() => handleDelete(voucher.id)}
                    className="text-gray-400 hover:text-red-500 transition cursor-pointer"
                    title="Delete or Deactivate Voucher"
                  >
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                    </svg>
                  </button>
                </div>

                {/* Voucher Code */}
                <h3 className="text-2xl font-mono font-black tracking-wider text-cafe-dark select-all">
                  {voucher.code}
                </h3>
                <p className="text-3xl font-serif font-black text-cafe-accent mt-2">
                  Rp {voucher.discount.toLocaleString('id-ID')}
                </p>

                {/* Description */}
                <p className="text-sm text-gray-500 mt-3 font-medium">
                  {voucher.description || 'No description provided.'}
                </p>
              </div>

              {/* Footer Terms */}
              <div className="border-t border-dashed border-cafe-border pt-4 mt-6 flex justify-between items-center text-xs font-bold text-gray-400">
                <span>LIMIT: {voucher.maxUsesPerUser} USE(S) PER EMAIL</span>
                <span className="text-cafe-accent">ALL BRANCHES</span>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Create Modal */}
      {isModalOpen && (
        <div className="fixed inset-0 bg-cafe-dark/40 backdrop-blur-sm z-50 flex items-center justify-center p-4 animate-fade-in">
          <div className="bg-white rounded-3xl max-w-lg w-full p-8 shadow-2xl relative overflow-hidden border border-cafe-border">
            {/* Header */}
            <div className="flex justify-between items-center mb-6">
              <h3 className="text-2xl font-serif font-bold text-cafe-dark">Create Voucher</h3>
              <button
                onClick={() => setIsModalOpen(false)}
                className="text-gray-400 hover:text-cafe-dark transition cursor-pointer"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
              </button>
            </div>

            {/* Error/Success Messages */}
            {errorMsg && (
              <div className="bg-red-50 text-red-700 px-4 py-3 rounded-xl text-sm font-semibold mb-4 border border-red-100">
                {errorMsg}
              </div>
            )}
            {successMsg && (
              <div className="bg-green-50 text-green-700 px-4 py-3 rounded-xl text-sm font-semibold mb-4 border border-green-100">
                {successMsg}
              </div>
            )}

            {/* Form */}
            <form onSubmit={handleAddVoucher} className="space-y-5">
              <div>
                <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">Voucher Code</label>
                <input
                  type="text"
                  required
                  placeholder="e.g. CAFEQCOFFEE"
                  value={code}
                  onChange={(e) => setCode(e.target.value.toUpperCase())}
                  className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/20 focus:outline-none focus:border-cafe-dark focus:bg-white font-mono uppercase tracking-wider transition"
                />
              </div>

              <div>
                <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">Discount Value (Rp)</label>
                <input
                  type="number"
                  required
                  min="1"
                  placeholder="e.g. 15000"
                  value={discount}
                  onChange={(e) => setDiscount(e.target.value)}
                  className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/20 focus:outline-none focus:border-cafe-dark focus:bg-white transition"
                />
              </div>

              <div>
                <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">Max Uses Per User/Email</label>
                <select
                  value={maxUses}
                  onChange={(e) => setMaxUses(Number(e.target.value))}
                  className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/20 focus:outline-none focus:border-cafe-dark focus:bg-white transition font-medium text-cafe-dark"
                >
                  <option value={1}>1 time per email</option>
                  <option value={2}>2 times per email</option>
                  <option value={3}>3 times per email</option>
                  <option value={5}>5 times per email</option>
                </select>
              </div>

              <div>
                <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">Description</label>
                <textarea
                  placeholder="e.g. Get Rp 15.000 off on any premium coffee selection"
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  rows={3}
                  className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/20 focus:outline-none focus:border-cafe-dark focus:bg-white transition"
                />
              </div>

              <div className="flex space-x-4 pt-4">
                <button
                  type="button"
                  onClick={() => setIsModalOpen(false)}
                  className="flex-1 px-4 py-3.5 rounded-xl border border-cafe-border font-semibold text-gray-500 hover:bg-gray-50 transition cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="flex-1 px-4 py-3.5 rounded-xl bg-cafe-dark hover:bg-cafe-dark/90 text-white font-semibold shadow-lg shadow-cafe-dark/15 transition cursor-pointer"
                >
                  Create
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
