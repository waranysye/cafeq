'use client';
import { useState, useEffect } from 'react';

export default function CustomersPage() {
  const [customers, setCustomers] = useState<any[]>([]);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [activeBranchName, setActiveBranchName] = useState('CafeQ Dago');

  const fetchCustomers = async () => {
    try {
      const savedBranch = typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : 'CafeQ Dago';
      const branchName = savedBranch || 'CafeQ Dago';
      setActiveBranchName(branchName);

      let branchId = 0;
      // Fetch actual branches to match by name
      const bRes = await fetch('http://localhost:3000/api/branches');
      const bJson = await bRes.json();
      if (bJson.success && bJson.data) {
        const match = bJson.data.find((b: any) => 
          b.name.toLowerCase().includes(branchName.toLowerCase()) ||
          branchName.toLowerCase().includes(b.name.toLowerCase())
        );
        if (match) {
          branchId = Number(match.id);
        }
      }

      const res = await fetch('http://localhost:3000/api/auth/users');
      const json = await res.json();
      if (json.success && json.data) {
        const dbCustomers = json.data.map((u: any) => {
          // Calculate branch-specific orders and spending dynamically from actual PostgreSQL database data
          const allOrders = u.orders || [];
          const branchOrders = allOrders.filter((o: any) => o.branchId === branchId);
          
          const totalOrders = branchOrders.length;
          const totalSpent = branchOrders.reduce((sum: number, o: any) => sum + (o.totalAmount || 0), 0);

          return {
            id: `C${String(u.id).padStart(3, '0')}`,
            name: u.name,
            email: u.email,
            phone: u.phone || 'No phone number',
            joined: new Date(u.createdAt).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' }),
            totalOrders,
            lifetimeValue: `Rp ${totalSpent.toLocaleString('id-ID')}`
          };
        });
        setCustomers(dbCustomers);
      }
      setLoading(false);
    } catch (err) {
      console.error('Failed to fetch customers', err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCustomers();
    const handleBranchChange = () => {
      fetchCustomers();
    };
    window.addEventListener('branchChanged', handleBranchChange);
    const interval = setInterval(fetchCustomers, 3000); // Live poll customer statistics

    return () => {
      window.removeEventListener('branchChanged', handleBranchChange);
      clearInterval(interval);
    };
  }, []);

  const filteredCustomers = customers.filter(c => 
    c.name.toLowerCase().includes(search.toLowerCase()) || 
    c.email.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div className="p-8 h-full flex flex-col">
      <div className="mb-6 flex justify-between items-end">
        <div>
          <h1 className="text-2xl font-serif font-bold text-cafe-dark">Customers Data ({activeBranchName})</h1>
          <p className="text-gray-500 font-medium">Branch-specific loyalty statistics from actual mobile client checkouts</p>
        </div>
      </div>

      <div className="bg-white rounded-3xl shadow-sm border border-cafe-border flex-1 flex flex-col overflow-hidden">
        <div className="p-6 border-b border-cafe-border flex justify-between items-center bg-cafe-surface/30">
          <div className="relative w-96">
            <input 
              type="text" 
              placeholder="Search by name or email..." 
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full bg-white border border-cafe-border rounded-xl pl-10 pr-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-cafe-accent transition" 
            />
            <svg className="w-5 h-5 absolute left-3 top-2.5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
          </div>
          <div className="text-sm font-bold text-gray-500">
            Total Registered: <span className="text-cafe-dark">{customers.length} Users</span>
          </div>
        </div>

        <div className="flex-1 overflow-auto">
          {loading ? (
            <div className="h-48 flex items-center justify-center text-cafe-accent font-bold animate-pulse">
              Loading Customers...
            </div>
          ) : (
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-white border-b border-cafe-border text-xs uppercase tracking-wider text-gray-500">
                  <th className="p-4 pl-8 font-bold">User</th>
                  <th className="p-4 font-bold">Contact Info</th>
                  <th className="p-4 font-bold">Joined Date</th>
                  <th className="p-4 font-bold">Total Orders</th>
                  <th className="p-4 font-bold text-right pr-8">Lifetime Value</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-cafe-border">
                {filteredCustomers.length > 0 ? filteredCustomers.map(user => (
                  <tr key={user.id} className="hover:bg-cafe-surface/20 transition">
                    <td className="p-4 pl-8 flex items-center space-x-4">
                      <div className="w-10 h-10 rounded-full bg-cafe-accent text-white flex items-center justify-center font-bold">
                        {user.name.charAt(0).toUpperCase()}
                      </div>
                      <div>
                        <p className="font-bold text-cafe-dark">{user.name}</p>
                        <p className="text-xs text-gray-400 font-medium">ID: {user.id}</p>
                      </div>
                    </td>
                    <td className="p-4">
                      <p className="text-sm font-semibold text-cafe-dark">{user.email}</p>
                      <p className="text-xs text-gray-500">{user.phone}</p>
                    </td>
                    <td className="p-4 text-sm font-semibold text-gray-600">{user.joined}</td>
                    <td className="p-4 text-sm font-bold text-cafe-dark">{user.totalOrders} <span className="text-xs text-gray-400 font-medium">orders</span></td>
                    <td className="p-4 pr-8 text-sm font-bold text-cafe-accent text-right">{user.lifetimeValue}</td>
                  </tr>
                )) : (
                  <tr>
                    <td colSpan={5} className="p-10 text-center text-gray-500 font-medium">
                      No users found.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </div>
  );
}
