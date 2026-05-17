'use client';
import { useState, useEffect } from 'react';

export default function Dashboard() {
  const [metrics, setMetrics] = useState<{
    revenue: number;
    totalOrders: number;
    occupancy: number;
    totalUsers: number;
    topItems: any[];
  }>({
    revenue: 0,
    totalOrders: 0,
    occupancy: 0,
    totalUsers: 0,
    topItems: []
  });
  const [selectedBranch, setSelectedBranch] = useState('CafeQ Dago');
  const [loading, setLoading] = useState(true);

  const fetchDashboardData = async () => {
    try {
      const activeBranchName = (typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : null) || 'CafeQ Dago';
      setSelectedBranch(activeBranchName);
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

      // Fetch orders
      const oRes = await fetch('http://localhost:3000/api/orders');
      const oJson = await oRes.json();
      
      // Fetch tables
      const tRes = await fetch('http://localhost:3000/api/tables');
      const tJson = await tRes.json();
      
      // Fetch users
      const uRes = await fetch('http://localhost:3000/api/auth/users');
      const uJson = await uRes.json();
      let totalRevenue = 0;
      let orderCount = 0;
      const itemMap: { [key: string]: { name: string; qty: number; totalPrice: number } } = {};

      if (oJson.success && oJson.data) {
        const branchOrders = oJson.data.filter((o: any) => o.branchId === branchId);
        orderCount = branchOrders.length;
        branchOrders.forEach((o: any) => {
          if (o.items) {
            o.items.forEach((item: any) => {
              const price = item.menu?.price || 0;
              const quantity = item.quantity || 0;
              const name = item.menu?.name || 'Item';
              totalRevenue += price * quantity;

              const key = item.menu?.id ? String(item.menu.id) : name;
              if (!itemMap[key]) {
                itemMap[key] = { name, qty: 0, totalPrice: 0 };
              }
              itemMap[key].qty += quantity;
              itemMap[key].totalPrice += price * quantity;
            });
          }
        });
      }
      
      // Sort and slice top 5 selling items dynamically from real customer orders
      const sortedTopItems = Object.values(itemMap)
        .sort((a, b) => b.qty - a.qty)
        .slice(0, 5);

      let occupancyPct = 0;
      if (tJson.success && tJson.data && tJson.data.length > 0) {
        const branchTables = tJson.data.filter((t: any) => t.branchId === branchId);
        if (branchTables.length > 0) {
          const busy = branchTables.filter((t: any) => t.status === 'occupied' || t.status === 'reserved').length;
          occupancyPct = Math.round((busy / branchTables.length) * 100);
        }
      }
      
      let userCount = 0;
      if (uJson.success && uJson.data) {
        userCount = uJson.data.length;
      }
      
      setMetrics({
        revenue: totalRevenue,
        totalOrders: orderCount,
        occupancy: occupancyPct,
        totalUsers: userCount,
        topItems: sortedTopItems
      });
      setLoading(false);
    } catch (err) {
      console.error(err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboardData();
    const handleBranchChange = () => {
      fetchDashboardData();
    };
    window.addEventListener('branchChanged', handleBranchChange);
    const interval = setInterval(fetchDashboardData, 3000); // Live poll dashboard every 3s
    
    return () => {
      window.removeEventListener('branchChanged', handleBranchChange);
      clearInterval(interval);
    };
  }, []);

  return (
    <div className="p-8 h-full flex flex-col">
      <div className="mb-6">
        <h1 className="text-2xl font-serif font-bold text-cafe-dark">Dashboard Overview</h1>
        <p className="text-gray-500 font-medium">Today's live metrics for {selectedBranch}</p>
      </div>

      {loading ? (
        <div className="h-64 flex items-center justify-center text-cafe-accent font-bold animate-pulse text-lg">
          Loading Dashboard Metrics...
        </div>
      ) : (
        <>
          {/* KPI Cards */}
          <div className="grid grid-cols-4 gap-6 mb-8">
            <div className="bg-white p-6 rounded-3xl shadow-sm border border-cafe-border">
              <p className="text-sm font-bold text-gray-500 uppercase tracking-wider mb-2">Today's Revenue</p>
              <h2 className="text-3xl font-bold text-cafe-dark mb-2">Rp {metrics.revenue.toLocaleString('id-ID')}</h2>
              <p className="text-sm font-semibold text-green-600 flex items-center">
                <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path></svg>
                Real-time Sync
              </p>
            </div>
            <div className="bg-white p-6 rounded-3xl shadow-sm border border-cafe-border">
              <p className="text-sm font-bold text-gray-500 uppercase tracking-wider mb-2">Total Orders</p>
              <h2 className="text-3xl font-bold text-cafe-dark mb-2">{metrics.totalOrders}</h2>
              <p className="text-sm font-semibold text-green-600 flex items-center">
                <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path></svg>
                Live Orders
              </p>
            </div>
            <div className="bg-white p-6 rounded-3xl shadow-sm border border-cafe-border">
              <p className="text-sm font-bold text-gray-500 uppercase tracking-wider mb-2">Active Customers</p>
              <h2 className="text-3xl font-bold text-cafe-dark mb-2">{metrics.totalUsers}</h2>
              <p className="text-sm font-semibold text-green-600 flex items-center">
                <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path></svg>
                Registered App Users
              </p>
            </div>
            <div className="bg-white p-6 rounded-3xl shadow-sm border border-cafe-border">
              <p className="text-sm font-bold text-gray-500 uppercase tracking-wider mb-2">Table Occupancy</p>
              <h2 className="text-3xl font-bold text-cafe-dark mb-2">{metrics.occupancy}%</h2>
              <div className="w-full bg-gray-200 rounded-full h-2 mt-3">
                <div className="bg-cafe-accent h-2 rounded-full" style={{ width: `${metrics.occupancy}%` }}></div>
              </div>
            </div>
          </div>

          <div className="flex-1 grid grid-cols-3 gap-6">
            {/* Chart Area */}
            <div className="col-span-2 bg-white rounded-3xl shadow-sm border border-cafe-border p-6 flex flex-col">
              <div className="flex justify-between items-center mb-6">
                <h3 className="font-serif font-bold text-lg text-cafe-dark">Revenue Trend</h3>
                <select className="bg-cafe-surface border-none text-xs font-bold py-1.5 px-3 rounded-lg">
                  <option>Today</option>
                  <option>This Week</option>
                </select>
              </div>
              <div className="flex-1 border-2 border-dashed border-gray-200 rounded-xl flex items-center justify-center bg-gray-50">
                <p className="text-gray-400 font-medium">[ Line Chart Visualization Placeholder ]</p>
              </div>
            </div>

            {/* Top Items */}
            <div className="bg-white rounded-3xl shadow-sm border border-cafe-border p-6">
              <h3 className="font-serif font-bold text-lg text-cafe-dark mb-6">Top Selling Items</h3>
              <div className="space-y-4">
                {metrics.topItems.length > 0 ? (
                  metrics.topItems.map((item: any, idx: number) => (
                    <div key={idx} className="flex justify-between items-center">
                      <div className="flex items-center">
                        <span className="w-6 text-sm font-bold text-gray-400">{idx + 1}.</span>
                        <div>
                          <p className="font-bold text-cafe-dark text-sm">{item.name}</p>
                          <p className="text-xs font-semibold text-gray-500">{item.qty} orders</p>
                        </div>
                      </div>
                      <span className="text-sm font-bold text-cafe-accent">Rp {item.totalPrice.toLocaleString('id-ID')}</span>
                    </div>
                  ))
                ) : (
                  <div className="h-48 flex flex-col items-center justify-center text-gray-400 font-medium text-sm text-center">
                    <svg className="w-10 h-10 mb-2 opacity-40 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                    No sales recorded for this branch yet.
                  </div>
                )}
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
}
