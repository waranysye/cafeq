'use client';

import { useState, useEffect } from 'react';

type OrderStatus = 'new' | 'preparing' | 'ready';

interface OrderItem {
  name: string;
  qty: number;
  notes?: string;
}

interface Order {
  id: string;
  table: string;
  time: string;
  status: OrderStatus;
  items: OrderItem[];
}

interface HistoryOrder {
  id: string;
  table: string;
  time: string;
  items: OrderItem[];
}

export default function KDS() {
  const [orders, setOrders] = useState<Order[]>([]);
  const [historyOrders, setHistoryOrders] = useState<HistoryOrder[]>([]);
  const [loading, setLoading] = useState(true);
  const [isHistoryOpen, setIsHistoryOpen] = useState(false);
  const [currentBranchName, setCurrentBranchName] = useState('CafeQ Dago');

  const fetchOrders = async () => {
    try {
      const activeBranchName = (typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : null) || 'CafeQ Dago';
      setCurrentBranchName(activeBranchName);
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

      const res = await fetch('http://localhost:3000/api/orders');
      const json = await res.json();
      if (json.success && json.data) {
        // Filter by branch
        const filtered = json.data.filter((o: any) => o.branchId === branchId || !o.branchId);

        // 1. Active Orders
        const dbOrders = filtered
          .filter((o: any) => o.status === 'pending' || o.status === 'preparing' || o.status === 'ready')
          .map((o: any) => ({
            id: `CQ-${o.id}`,
            table: o.cafeTable?.number ? `Table ${o.cafeTable.number}` : (o.tableId ? `Table ${((o.tableId - 1) % 18) + 1}` : 'Mobile Order'),
            time: 'Just now',
            status: o.status === 'pending' ? 'new' : o.status,
            items: o.items.map((item: any) => ({
              name: item.menu?.name || 'Beverage',
              qty: item.quantity,
              notes: item.notes || ''
            }))
          }));
        setOrders(dbOrders);

        // 2. Served History Orders
        const dbHistory = filtered
          .filter((o: any) => o.status === 'served' || o.status === 'completed')
          .map((o: any) => ({
            id: `CQ-${o.id}`,
            table: o.cafeTable?.number ? `Table ${o.cafeTable.number}` : (o.tableId ? `Table ${((o.tableId - 1) % 18) + 1}` : 'Mobile Order'),
            time: o.updatedAt 
              ? new Date(o.updatedAt).toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' }) 
              : 'Served',
            items: o.items.map((item: any) => ({
              name: item.menu?.name || 'Beverage',
              qty: item.quantity,
              notes: item.notes || ''
            }))
          }));
        setHistoryOrders(dbHistory);
      }
      setLoading(false);
    } catch (err) {
      console.error('Express KDS fetch failed', err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchOrders();
    const handleBranchChange = () => {
      fetchOrders();
    };
    window.addEventListener('branchChanged', handleBranchChange);
    const interval = setInterval(fetchOrders, 3000);
    
    return () => {
      window.removeEventListener('branchChanged', handleBranchChange);
      clearInterval(interval);
    };
  }, []);

  const moveOrder = async (id: string, newStatus: OrderStatus) => {
    // Optimistic update
    setOrders((prev) =>
      prev.map((o) => (o.id === id ? { ...o, status: newStatus } : o))
    );

    try {
      const rawId = id.replace('CQ-', '');
      const dbStatus = newStatus === 'new' ? 'pending' : newStatus;
      await fetch(`http://localhost:3000/api/orders/${rawId}/status`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status: dbStatus })
      });
    } catch (err) {
      console.error('Failed to update KDS order status in DB', err);
    }
  };

  const finishOrder = async (id: string) => {
    setOrders((prev) => prev.filter((o) => o.id !== id));

    try {
      const rawId = id.replace('CQ-', '');
      await fetch(`http://localhost:3000/api/orders/${rawId}/status`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status: 'served' })
      });
      fetchOrders(); // Refresh lists
    } catch (err) {
      console.error('Failed to finish KDS order in DB', err);
    }
  };

  const getColColor = (status: OrderStatus) => {
    switch (status) {
      case 'new': return 'border-cafe-accent/20 bg-white';
      case 'preparing': return 'border-orange-200 bg-orange-50';
      case 'ready': return 'border-green-200 bg-green-50';
      default: return 'bg-white';
    }
  };

  const renderColumn = (title: string, status: OrderStatus, count: number) => {
    const colOrders = orders.filter((o) => o.status === status);
    
    return (
      <div className="flex-1 flex flex-col min-w-[320px] max-w-sm">
        <div className="mb-4 flex items-center justify-between px-2">
          <h2 className="text-lg font-serif font-bold text-cafe-dark">{title}</h2>
          <span className="bg-cafe-dark text-white text-xs font-bold px-2 py-1 rounded-md">{count}</span>
        </div>
        
        <div className="flex-1 overflow-y-auto space-y-4 px-2 pb-8">
          {colOrders.map((order) => (
            <div key={order.id} className={`p-5 rounded-2xl border-2 shadow-sm flex flex-col ${getColColor(status)}`}>
              <div className="flex justify-between items-start mb-3 border-b border-black/5 pb-3">
                <div>
                  <h3 className="font-bold text-cafe-dark text-xl">#{order.id}</h3>
                  <p className="text-sm font-semibold text-cafe-accent">{order.table}</p>
                </div>
                <div className="text-right">
                  <span className="text-xs font-bold text-gray-500 bg-white px-2 py-1 rounded-md border border-gray-200">
                    <span className="inline-block w-2 h-2 rounded-full bg-red-400 mr-1 animate-pulse"></span>
                    {order.time}
                  </span>
                </div>
              </div>
              
              <ul className="flex-1 space-y-3 mb-5">
                {order.items.map((item, idx) => (
                  <li key={idx} className="flex items-start">
                    <span className="font-bold text-cafe-dark w-6">{item.qty}x</span>
                    <div>
                      <p className="font-semibold text-cafe-dark text-sm">{item.name}</p>
                      {item.notes && <p className="text-xs text-red-600 font-medium bg-red-50 inline-block px-1.5 py-0.5 rounded mt-1 border border-red-100">{item.notes}</p>}
                    </div>
                  </li>
                ))}
              </ul>
              
              <div className="pt-3 border-t border-black/5">
                {status === 'new' && (
                  <button onClick={() => moveOrder(order.id, 'preparing')} className="w-full py-2.5 bg-cafe-dark text-white font-bold rounded-xl hover:bg-cafe-dark/90 transition shadow-md cursor-pointer">
                    Start Preparing
                  </button>
                )}
                {status === 'preparing' && (
                  <button onClick={() => moveOrder(order.id, 'ready')} className="w-full py-2.5 bg-orange-500 text-white font-bold rounded-xl hover:bg-orange-600 transition shadow-md cursor-pointer">
                    Mark as Ready
                  </button>
                )}
                {status === 'ready' && (
                  <button onClick={() => finishOrder(order.id)} className="w-full py-2.5 bg-green-600 text-white font-bold rounded-xl hover:bg-green-700 transition shadow-md cursor-pointer">
                    Handed to Customer
                  </button>
                )}
              </div>
            </div>
          ))}
          {colOrders.length === 0 && (
            <div className="h-32 border-2 border-dashed border-gray-200 rounded-2xl flex items-center justify-center text-gray-400 font-medium">
              No orders
            </div>
          )}
        </div>
      </div>
    );
  };

  return (
    <div className="p-8 h-full flex flex-col relative">
      <div className="mb-6 flex justify-between items-end">
        <div>
          <h1 className="text-2xl font-serif font-bold text-cafe-dark">Kitchen Display System</h1>
          <p className="text-gray-500 font-medium">Live incoming orders from Cashier and Mobile App ({currentBranchName})</p>
        </div>
        <div className="flex space-x-3">
          <button
            onClick={() => setIsHistoryOpen(true)}
            className="px-4 py-2 bg-white border border-cafe-border rounded-lg text-sm font-bold text-cafe-dark hover:bg-cafe-surface cursor-pointer transition"
          >
            View History ({historyOrders.length})
          </button>
          <button className="px-4 py-2 bg-cafe-accent text-white rounded-lg text-sm font-bold hover:bg-cafe-accent/90 shadow-sm cursor-pointer transition">
            Pause New Orders
          </button>
        </div>
      </div>

      <div className="flex-1 flex gap-6 overflow-x-auto pb-4">
        {loading ? (
          <div className="flex-1 flex items-center justify-center text-cafe-accent font-bold animate-pulse">
            Loading KDS...
          </div>
        ) : (
          <>
            {renderColumn('New Orders', 'new', orders.filter(o => o.status === 'new').length)}
            {renderColumn('Preparing', 'preparing', orders.filter(o => o.status === 'preparing').length)}
            {renderColumn('Ready for Pickup', 'ready', orders.filter(o => o.status === 'ready').length)}
          </>
        )}
      </div>

      {/* History Modal Side Panel */}
      {isHistoryOpen && (
        <div className="fixed inset-0 bg-cafe-dark/40 backdrop-blur-sm z-50 flex justify-end animate-fade-in">
          <div className="bg-white max-w-lg w-full h-full p-8 shadow-2xl flex flex-col justify-between border-l border-cafe-border">
            <div>
              {/* Header */}
              <div className="flex justify-between items-center mb-6 border-b border-cafe-border pb-4">
                <div>
                  <h3 className="text-2xl font-serif font-bold text-cafe-dark">Served Order History</h3>
                  <p className="text-xs text-gray-500 font-bold mt-1 uppercase tracking-wider">{currentBranchName}</p>
                </div>
                <button
                  onClick={() => setIsHistoryOpen(false)}
                  className="text-gray-400 hover:text-cafe-dark transition cursor-pointer"
                >
                  <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M6 18L18 6M6 6l12 12"></path>
                  </svg>
                </button>
              </div>

              {/* History List */}
              <div className="overflow-y-auto max-h-[70vh] space-y-4 pr-2">
                {historyOrders.length === 0 ? (
                  <div className="text-center py-20 text-gray-400 font-medium">
                    No orders have been completed yet in this branch.
                  </div>
                ) : (
                  historyOrders.map((order) => (
                    <div key={order.id} className="p-5 rounded-2xl border border-cafe-border bg-cafe-surface/20 flex flex-col">
                      <div className="flex justify-between items-start mb-3 border-b border-black/5 pb-2">
                        <div>
                          <span className="text-xs font-extrabold text-green-700 bg-green-50 px-2 py-0.5 rounded-md border border-green-200 uppercase tracking-wider">
                            Served
                          </span>
                          <h4 className="font-bold text-cafe-dark text-lg mt-1">#{order.id}</h4>
                          <p className="text-xs font-semibold text-cafe-accent">{order.table}</p>
                        </div>
                        <span className="text-xs font-bold text-gray-400 bg-white px-2.5 py-1 rounded-md border border-gray-100">
                          {order.time}
                        </span>
                      </div>

                      <ul className="space-y-2">
                        {order.items.map((item, idx) => (
                          <li key={idx} className="flex items-center text-sm">
                            <span className="font-bold text-cafe-dark w-6">{item.qty}x</span>
                            <span className="text-cafe-dark font-medium">{item.name}</span>
                          </li>
                        ))}
                      </ul>
                    </div>
                  ))
                )}
              </div>
            </div>

            {/* Footer */}
            <button
              onClick={() => setIsHistoryOpen(false)}
              className="w-full py-4 bg-cafe-dark hover:bg-cafe-dark/95 text-white font-bold rounded-xl transition shadow-lg shadow-cafe-dark/10 cursor-pointer text-center"
            >
              Back to Active KDS
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
