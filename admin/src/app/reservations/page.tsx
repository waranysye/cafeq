'use client';
import { useState, useEffect } from 'react';

export default function Reservations() {
  const [reservations, setReservations] = useState<any[]>([]);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [formData, setFormData] = useState({ name: '', date: '', time: '', people: 2, table: 'Auto-assign' });
  const [loading, setLoading] = useState(true);

  const fetchReservations = async () => {
    try {
      const activeBranchName = (typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : null) || 'CafeQ Dago';
      let branchId = 0;

      // Fetch actual branches to match by name
      const bRes = await fetch('http://localhost:3000/api/branches');
      const bJson = await bRes.json();
      if (bJson.success && bJson.data) {
        const match = bJson.data.find((b: any) => 
          b.name.toLowerCase().includes(activeBranchName.toLowerCase()) ||
          activeBranchName.toLowerCase().includes(b.name.toLowerCase())
        );
        if (match) {
          branchId = Number(match.id);
        }
      }

      const res = await fetch('http://localhost:3000/api/reservations');
      const json = await res.json();
      if (json.success && json.data) {
        const dbReservations = json.data
          .filter((r: any) => r.branchId === branchId || !r.branchId)
          .map((r: any) => ({
            id: `RS-${r.id}`,
            name: r.user?.name || 'Guest',
            date: new Date(r.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
            time: new Date(r.date).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: false }),
            people: r.people,
            table: `T${r.cafeTable?.number ? (((r.cafeTable.number - 1) % 18) + 1) : 'Auto'}`,
            status: r.status
          }));
        setReservations(dbReservations);
      }
      setLoading(false);
    } catch (err) {
      console.error('Express server not reachable', err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReservations();
    const handleBranchChange = () => {
      fetchReservations();
    };
    window.addEventListener('branchChanged', handleBranchChange);
    const interval = setInterval(fetchReservations, 3000); // Poll every 3s
    
    return () => {
      window.removeEventListener('branchChanged', handleBranchChange);
      clearInterval(interval);
    };
  }, []);

  const markStatus = async (id: string, status: string) => {
    if (id.startsWith('RS-')) {
      try {
        const numericId = id.split('-')[1];
        await fetch(`http://localhost:3000/api/reservations/${numericId}/status`, {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ status })
        });
        fetchReservations();
      } catch (err) {
        console.error(err);
      }
    }
  };

  const handleCreateBooking = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      let branchId = 1;
      const savedBranch = typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : null;
      if (savedBranch === 'CafeQ Sudirman') {
        branchId = 2;
      } else if (savedBranch === 'CafeQ Dago') {
        branchId = 3;
      }

      const res = await fetch('http://localhost:3000/api/reservations', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          branchId,
          people: formData.people,
          date: new Date(`${formData.date}T${formData.time}`).toISOString(),
          area: formData.table.includes('Indoor') ? 'Indoor' : formData.table.includes('Outdoor') ? 'Outdoor' : 'Smoking'
        })
      });
      if (res.ok) {
        fetchReservations();
        setIsModalOpen(false);
        setFormData({ name: '', date: '', time: '', people: 2, table: 'Auto-assign' });
      }
    } catch (err) {
      console.error(err);
    }
  };

  return (
    <div className="p-8 h-full flex flex-col">
      <div className="mb-6 flex justify-between items-end">
        <div>
          <h1 className="text-2xl font-serif font-bold text-cafe-dark">Reservations</h1>
          <p className="text-gray-500 font-medium">Manage priority bookings and capacity overrides</p>
        </div>
        <div className="flex space-x-3">
          <input type="date" className="px-4 py-2 bg-white border border-cafe-border rounded-lg text-sm font-bold text-cafe-dark focus:outline-none" />
          <button 
            onClick={() => setIsModalOpen(true)}
            className="px-4 py-2 bg-cafe-dark text-white rounded-lg text-sm font-bold hover:bg-cafe-dark/90 shadow-sm transition"
          >
            + New Booking
          </button>
        </div>
      </div>

      <div className="bg-white rounded-3xl shadow-sm border border-cafe-border flex-1 flex flex-col overflow-hidden p-6 relative">
        <div className="grid grid-cols-3 gap-6 mb-6">
          <div className="bg-orange-50 border border-orange-100 p-4 rounded-xl">
            <p className="text-xs font-bold text-orange-600 uppercase mb-1">Upcoming Today</p>
            <p className="text-2xl font-bold text-cafe-dark">{reservations.filter(r => r.status === 'upcoming').length}</p>
          </div>
          <div className="bg-green-50 border border-green-100 p-4 rounded-xl">
            <p className="text-xs font-bold text-green-600 uppercase mb-1">Arrived / Seated</p>
            <p className="text-2xl font-bold text-cafe-dark">{reservations.filter(r => r.status === 'arrived').length}</p>
          </div>
          <div className="bg-gray-50 border border-gray-200 p-4 rounded-xl">
            <p className="text-xs font-bold text-gray-500 uppercase mb-1">Total Bookings</p>
            <p className="text-2xl font-bold text-cafe-dark">{reservations.length}</p>
          </div>
        </div>

        <div className="flex-1 overflow-auto">
          {loading ? (
            <div className="h-48 flex items-center justify-center text-cafe-accent font-bold animate-pulse">
              Loading Reservations...
            </div>
          ) : reservations.length === 0 ? (
            <div className="h-48 flex flex-col items-center justify-center text-gray-400 font-medium">
              <svg className="w-12 h-12 mb-3 opacity-40" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
              </svg>
              No real-time bookings found for this branch in PostgreSQL.
            </div>
          ) : (
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-cafe-border text-xs uppercase tracking-wider text-gray-500">
                  <th className="py-3 font-bold">Booking ID</th>
                  <th className="py-3 font-bold">Customer</th>
                  <th className="py-3 font-bold">Time</th>
                  <th className="py-3 font-bold">Table/Pax</th>
                  <th className="py-3 font-bold">Status</th>
                  <th className="py-3 font-bold text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {reservations.map(res => (
                  <tr key={res.id} className="hover:bg-gray-50">
                    <td className="py-4 font-bold text-cafe-dark">{res.id}</td>
                    <td className="py-4 font-bold text-cafe-dark">{res.name}</td>
                    <td className="py-4 font-semibold text-gray-600">{res.date} <br/><span className="text-cafe-accent">{res.time}</span></td>
                    <td className="py-4 font-semibold text-gray-600">{res.table} <br/><span className="text-xs bg-gray-200 px-2 py-0.5 rounded text-gray-700">{res.people} Pax</span></td>
                    <td className="py-4">
                      {res.status === 'upcoming' && <span className="bg-orange-100 text-orange-700 text-xs font-bold px-2 py-1 rounded">UPCOMING</span>}
                      {res.status === 'arrived' && <span className="bg-green-100 text-green-700 text-xs font-bold px-2 py-1 rounded">ARRIVED</span>}
                      {res.status === 'no_show' && <span className="bg-red-100 text-red-700 text-xs font-bold px-2 py-1 rounded">NO SHOW</span>}
                    </td>
                    <td className="py-4 text-right">
                      {res.status === 'upcoming' && (
                        <div className="space-x-2">
                          <button onClick={() => markStatus(res.id, 'arrived')} className="bg-cafe-dark text-white text-xs font-bold px-3 py-1.5 rounded hover:bg-cafe-dark/80 transition">Check In</button>
                          <button onClick={() => markStatus(res.id, 'no_show')} className="bg-red-50 text-red-600 text-xs font-bold px-3 py-1.5 rounded hover:bg-red-100 transition">No Show</button>
                        </div>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {/* New Booking Modal */}
      {isModalOpen && (
        <div className="absolute inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm rounded-3xl">
          <div className="bg-white p-8 rounded-3xl shadow-2xl w-full max-w-md border border-cafe-border">
            <h2 className="text-2xl font-serif font-bold text-cafe-dark mb-6">Create New Booking</h2>
            <form onSubmit={handleCreateBooking} className="space-y-4">
              <div>
                <label className="block text-sm font-bold text-cafe-dark mb-1">Customer Name</label>
                <input 
                  type="text" 
                  required
                  value={formData.name}
                  onChange={e => setFormData({...formData, name: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  placeholder="e.g. John Smith"
                />
              </div>
              <div className="flex space-x-4">
                <div className="flex-1">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Date</label>
                  <input 
                    type="date" 
                    required
                    value={formData.date}
                    onChange={e => setFormData({...formData, date: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  />
                </div>
                <div className="flex-1">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Time</label>
                  <input 
                    type="time" 
                    required
                    value={formData.time}
                    onChange={e => setFormData({...formData, time: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  />
                </div>
              </div>
              <div className="flex space-x-4">
                <div className="flex-1">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Party Size (Pax)</label>
                  <input 
                    type="number" 
                    required
                    min="1"
                    value={formData.people}
                    onChange={e => setFormData({...formData, people: parseInt(e.target.value)})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  />
                </div>
                <div className="flex-1">
                  <label className="block text-sm font-bold text-cafe-dark mb-1">Assign Table</label>
                  <select 
                    value={formData.table}
                    onChange={e => setFormData({...formData, table: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
                  >
                    <option>Auto-assign</option>
                    <option>T1 (Indoor, 2px)</option>
                    <option>T4 (Indoor, 6px)</option>
                    <option>T10 (Outdoor, 4px)</option>
                    <option>T15 (Smoking, 2px)</option>
                  </select>
                </div>
              </div>
              <div className="mt-8 flex justify-end space-x-3 pt-4">
                <button 
                  type="button"
                  onClick={() => setIsModalOpen(false)}
                  className="px-5 py-2.5 text-cafe-dark font-bold hover:bg-gray-100 rounded-xl transition"
                >
                  Cancel
                </button>
                <button 
                  type="submit"
                  className="px-6 py-2.5 bg-cafe-dark text-white font-bold rounded-xl hover:bg-cafe-dark/90 shadow-lg transition"
                >
                  Confirm Booking
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
