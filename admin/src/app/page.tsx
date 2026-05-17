'use client';
import { useState, useEffect } from 'react';

export default function HostStand() {
  const [selectedQueue, setSelectedQueue] = useState<number | null>(null);
  const [selectedBooking, setSelectedBooking] = useState<number | null>(null);
  const [tables, setTables] = useState<any[]>([]);
  const [queues, setQueues] = useState<any[]>([]);
  const [bookings, setBookings] = useState<any[]>([]);
  const [activeTab, setActiveTab] = useState<'queue' | 'booking'>('queue');
  const [loading, setLoading] = useState(true);

  const fetchData = async () => {
    try {
      // 1. Fetch branches to resolve dynamic database IDs
      const bRes = await fetch('http://localhost:3000/api/branches');
      const bJson = await bRes.json();
      let branchId = 1;
      
      const savedBranch = typeof window !== 'undefined' ? localStorage.getItem('selectedBranch') : 'CafeQ Dago';
      const activeBranchName = savedBranch || 'CafeQ Dago';

      if (bJson.success && bJson.data) {
        const match = bJson.data.find((b: any) => 
          b.name.toLowerCase().includes(activeBranchName.toLowerCase()) ||
          activeBranchName.toLowerCase().includes(b.name.toLowerCase())
        );
        if (match) {
          branchId = Number(match.id);
        }
      }

      // 2. Fetch tables
      const tRes = await fetch('http://localhost:3000/api/tables');
      const tJson = await tRes.json();
      if (tJson.success && tJson.data) {
        const branchTables = tJson.data.filter((t: any) => t.branchId === branchId);
        setTables(branchTables);
      }

      // 3. Fetch queues
      const qRes = await fetch('http://localhost:3000/api/queue/all');
      const qJson = await qRes.json();
      if (qJson.success && qJson.data) {
        const dbQueues = qJson.data
          .filter((q: any) => q.status === 'waiting' && q.branchId === branchId)
          .map((q: any) => ({
            id: q.id,
            name: q.user?.name || 'Walk-In Guest',
            people: q.people || 2,
            number: 'A-' + String(q.number).padStart(3, '0'),
            waitTime: 'Just now',
            status: q.status,
            area: q.area || 'Indoor'
          }));
        setQueues(dbQueues);
      }

      // 4. Fetch bookings (reservations)
      const rRes = await fetch('http://localhost:3000/api/reservations');
      const rJson = await rRes.json();
      if (rJson.success && rJson.data) {
        const dbBookings = rJson.data
          .filter((r: any) => r.status === 'upcoming' && r.branchId === branchId)
          .map((r: any) => ({
            id: r.id,
            name: r.user?.name || 'Guest Booked',
            people: r.people || 2,
            number: 'RS-' + String(r.id),
            date: new Date(r.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
            time: new Date(r.date).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: false }),
            status: r.status,
            area: r.area || 'Indoor'
          }));
        setBookings(dbBookings);
      }

      setLoading(false);
    } catch (err) {
      console.error('Express backend not reachable', err);
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
    const handleBranchChange = () => {
      fetchData();
    };
    window.addEventListener('branchChanged', handleBranchChange);
    const interval = setInterval(fetchData, 3000); // poll every 3s for real-time live floor plan
    
    return () => {
      window.removeEventListener('branchChanged', handleBranchChange);
      clearInterval(interval);
    };
  }, []);

  const activeQueue = queues.find((q) => q.id === selectedQueue);
  const activeBooking = bookings.find((b) => b.id === selectedBooking);
  const activeSession = activeQueue || activeBooking;

  const handleTableClick = async (tableId: number) => {
    const table = tables.find(t => t.id === tableId);
    if (!table) return;

    if (table.status === 'reserved') {
      return; // Admin cannot click reserved tables until customer checks in/cancels
    }

    let nextStatus = '';

    // If the table is OCCUPIED, it can ALWAYS be clicked to clear it (make available)!
    if (table.status === 'occupied') {
      nextStatus = 'available';
    } 
    // If the table is AVAILABLE, it can ONLY be clicked/assigned if there is an active session
    // AND it matches the exact capacity and area!
    else if (table.status === 'available') {
      if (!activeSession) return; // Locked if no session selected!

      const tA = table.area.toLowerCase();
      const sA = activeSession.area.toLowerCase();
      const areaMatches = tA === sA || 
                          (tA.includes("smoking") && sA.includes("smoking")) ||
                          (tA.includes("indoor") && sA.includes("indoor")) ||
                          (tA.includes("outdoor") && sA.includes("outdoor"));

      const capacityMatches = table.capacity === activeSession.people;

      if (!capacityMatches || !areaMatches) {
        return; // Locked if it doesn't match!
      }

      nextStatus = 'occupied';
    } else {
      return;
    }

    try {
      // 1. Update table status on server
      await fetch(`http://localhost:3000/api/tables/${tableId}/status`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status: nextStatus })
      });
      
      // 2. If we just seated an active queue/booking
      if (nextStatus === 'occupied') {
        if (activeQueue) {
          const adminName = typeof window !== 'undefined' ? (localStorage.getItem('adminName') || 'Prema Admin') : 'Prema Admin';
          await fetch(`http://localhost:3000/api/queue/ready`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              queueId: activeQueue.id,
              tableId: tableId,
              hostName: adminName
            })
          });
        }

        if (activeBooking) {
          await fetch(`http://localhost:3000/api/reservations/${activeBooking.id}/status`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              status: 'arrived',
              tableId: tableId
            })
          });
        }

        // Reset selected session after seating
        setSelectedQueue(null);
        setSelectedBooking(null);
      }

      fetchData();
    } catch (err) {
      console.error(err);
    }
  };

  const renderTable = (t: any) => {
    let bgColor = 'bg-status-available border-status-available-text/30 text-status-available-text';
    if (t.status === 'occupied') bgColor = 'bg-status-occupied border-status-occupied-text/30 text-status-occupied-text';
    if (t.status === 'reserved') bgColor = 'bg-status-reserved border-status-reserved-text/30 text-status-reserved-text';

    let opacity = 'opacity-100';
    let pulse = '';
    
    // Occupied tables are clickable to clear
    if (t.status === 'occupied') {
      opacity = 'opacity-100 cursor-pointer hover:opacity-80';
    }
    // Reserved tables are completely locked/unclickable for admin
    else if (t.status === 'reserved') {
      opacity = 'opacity-100 pointer-events-none cursor-not-allowed';
    } 
    // Available tables
    else {
      if (activeSession) {
        const tA = t.area.toLowerCase();
        const sA = activeSession.area.toLowerCase();
        const areaMatches = tA === sA || 
                            (tA.includes("smoking") && sA.includes("smoking")) ||
                            (tA.includes("indoor") && sA.includes("indoor")) ||
                            (tA.includes("outdoor") && sA.includes("outdoor"));

        const capacityMatches = t.capacity === activeSession.people;

        if (!capacityMatches || !areaMatches) {
          opacity = 'opacity-20 grayscale pointer-events-none';
        } else {
          // Glow green for matched available tables!
          bgColor = 'bg-green-100 border-green-500 text-green-800';
          pulse = 'ring-4 ring-green-400 ring-offset-2 animate-pulse cursor-pointer shadow-lg';
        }
      } else {
        // If no session is active, available tables are faded and unclickable
        opacity = 'opacity-50 pointer-events-none';
      }
    }

    // Standardize sequential table numbers locally (1 to 18) for premium aesthetics across all branches
    const displayNum = ((t.number - 1) % 18) + 1;

    return (
      <div 
        key={t.id} 
        onClick={() => handleTableClick(t.id)}
        className={`relative flex flex-col items-center justify-center p-4 rounded-2xl border-2 transition-all duration-300 ${bgColor} ${opacity} ${pulse}`}
      >
        <span className="text-2xl font-bold font-serif mb-1">T{displayNum}</span>
        <div className="flex items-center space-x-1 opacity-80">
          <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path></svg>
          <span className="text-sm font-semibold">{t.capacity}</span>
        </div>
        {t.status === 'occupied' && (
          <div className="absolute -top-2 -right-2 bg-white text-[10px] font-bold px-2 py-0.5 rounded-full shadow-sm text-status-occupied-text border border-status-occupied-text/30">
            Clear
          </div>
        )}
      </div>
    );
  };

  return (
    <div className="p-8 h-full flex gap-8">
      {/* Left Panel: Queue & Booking List */}
      <div className="w-1/3 flex flex-col bg-white rounded-3xl shadow-sm border border-cafe-border overflow-hidden">
        <div className="p-6 border-b border-cafe-border bg-cafe-surface/30">
          {/* Tab Selector */}
          <div className="flex space-x-2 p-1 bg-gray-100 rounded-xl mb-4">
            <button
              onClick={() => {
                setActiveTab('queue');
                setSelectedBooking(null);
              }}
              className={`flex-1 py-2 text-center text-xs font-bold rounded-lg transition-all ${activeTab === 'queue' ? 'bg-cafe-dark text-white shadow-sm' : 'text-gray-500 hover:text-gray-900'}`}
            >
              Waiting List ({queues.length})
            </button>
            <button
              onClick={() => {
                setActiveTab('booking');
                setSelectedQueue(null);
              }}
              className={`flex-1 py-2 text-center text-xs font-bold rounded-lg transition-all ${activeTab === 'booking' ? 'bg-cafe-dark text-white shadow-sm' : 'text-gray-500 hover:text-gray-900'}`}
            >
              Bookings List ({bookings.length})
            </button>
          </div>

          <div className="flex justify-between items-center mb-3">
            <h2 className="text-lg font-serif font-bold text-cafe-dark">
              {activeTab === 'queue' ? 'Walk-in Waiting' : 'Upcoming Bookings'}
            </h2>
          </div>
          <div className="relative">
            <input type="text" placeholder="Search name or ticket..." className="w-full bg-white border border-cafe-border rounded-xl pl-10 pr-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-cafe-accent" />
            <svg className="w-5 h-5 absolute left-3 top-2.5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
          </div>
        </div>

        <div className="flex-1 overflow-y-auto p-4 space-y-3">
          {activeTab === 'queue' ? (
            queues.map((q) => (
              <div 
                key={q.id}
                onClick={() => setSelectedQueue(q.id === selectedQueue ? null : q.id)}
                className={`p-4 rounded-2xl border-2 transition cursor-pointer ${selectedQueue === q.id ? 'border-cafe-accent bg-cafe-accent/5' : 'border-cafe-border hover:border-cafe-accent/40 bg-white'}`}
              >
                <div className="flex justify-between items-start mb-2">
                  <div>
                    <span className="text-xs font-bold text-cafe-accent tracking-wider uppercase mb-1 block">Ticket {q.number}</span>
                    <h3 className="font-bold text-cafe-dark text-lg">{q.name}</h3>
                  </div>
                  <div className="text-right">
                    <span className="text-xs text-gray-500 font-medium block">Waited</span>
                    <span className="font-bold text-cafe-dark">{q.waitTime}</span>
                  </div>
                </div>
                <div className="flex items-center justify-between mt-4">
                  <div className="flex items-center space-x-2">
                    <div className="flex items-center space-x-2 text-gray-600 bg-cafe-surface px-3 py-1.5 rounded-lg">
                      <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path></svg>
                      <span className="text-sm font-semibold">{q.people} Pax</span>
                    </div>
                    <div className="text-xs font-bold uppercase tracking-wider text-cafe-accent bg-cafe-accent/5 border border-cafe-accent/10 px-2.5 py-1.5 rounded-lg">
                      {q.area}
                    </div>
                  </div>
                  
                  {selectedQueue === q.id ? (
                    <button className="bg-cafe-accent text-white text-sm font-bold px-4 py-2 rounded-xl shadow-md animate-pulse">
                      Select Table &rarr;
                    </button>
                  ) : (
                    <button className="text-cafe-accent text-sm font-bold px-3 py-1 rounded-lg hover:bg-cafe-accent/10 transition">
                      Call
                    </button>
                  )}
                </div>
              </div>
            ))
          ) : (
            bookings.map((b) => (
              <div 
                key={b.id}
                onClick={() => setSelectedBooking(b.id === selectedBooking ? null : b.id)}
                className={`p-4 rounded-2xl border-2 transition cursor-pointer ${selectedBooking === b.id ? 'border-cafe-accent bg-cafe-accent/5' : 'border-cafe-border hover:border-cafe-accent/40 bg-white'}`}
              >
                <div className="flex justify-between items-start mb-2">
                  <div>
                    <span className="text-xs font-bold text-cafe-accent tracking-wider uppercase mb-1 block">Booking ID {b.number}</span>
                    <h3 className="font-bold text-cafe-dark text-lg">{b.name}</h3>
                  </div>
                  <div className="text-right">
                    <span className="text-xs text-gray-500 font-medium block">Date & Time</span>
                    <span className="font-bold text-cafe-dark text-xs block">{b.date}</span>
                    <span className="font-bold text-cafe-accent text-sm block">{b.time}</span>
                  </div>
                </div>
                <div className="flex items-center justify-between mt-4">
                  <div className="flex items-center space-x-2">
                    <div className="flex items-center space-x-2 text-gray-600 bg-cafe-surface px-3 py-1.5 rounded-lg">
                      <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path></svg>
                      <span className="text-sm font-semibold">{b.people} Pax</span>
                    </div>
                    <div className="text-xs font-bold uppercase tracking-wider text-cafe-accent bg-cafe-accent/5 border border-cafe-accent/10 px-2.5 py-1.5 rounded-lg">
                      {b.area}
                    </div>
                  </div>
                  
                  {selectedBooking === b.id ? (
                    <button className="bg-cafe-accent text-white text-sm font-bold px-4 py-2 rounded-xl shadow-md animate-pulse">
                      Select Table &rarr;
                    </button>
                  ) : (
                    <button 
                      onClick={async (e) => {
                        e.stopPropagation(); // Avoid selecting the card
                        try {
                          await fetch(`http://localhost:3000/api/reservations/${b.id}/status`, {
                            method: 'PUT',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ status: 'arrived' })
                          });
                          fetchData();
                        } catch (err) {
                          console.error(err);
                        }
                      }}
                      className="text-cafe-accent text-sm font-bold px-3 py-1 rounded-lg hover:bg-cafe-accent/10 transition"
                    >
                      Arrived
                    </button>
                  )}
                </div>
              </div>
            ))
          )}

          {activeTab === 'queue' && queues.length === 0 && (
            <div className="h-full flex flex-col items-center justify-center text-gray-400 pb-10">
              <svg className="w-16 h-16 mb-4 opacity-50" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M14.828 14.828a4 4 0 01-5.656 0M9 10h.01M15 10h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
              <p className="font-medium text-lg">Queue is empty</p>
            </div>
          )}

          {activeTab === 'booking' && bookings.length === 0 && (
            <div className="h-full flex flex-col items-center justify-center text-gray-400 pb-10">
              <svg className="w-16 h-16 mb-4 opacity-50" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
              <p className="font-medium text-lg">No bookings today</p>
            </div>
          )}
        </div>
      </div>

      {/* Right Panel: Interactive Floor Plan */}
      <div className="w-2/3 flex flex-col bg-white rounded-3xl shadow-sm border border-cafe-border overflow-hidden">
        <div className="p-6 border-b border-cafe-border flex justify-between items-center bg-cafe-surface/30">
          <h2 className="text-xl font-serif font-bold text-cafe-dark">Live Floor Plan</h2>
          <div className="flex space-x-6 text-sm font-semibold">
            <div className="flex items-center"><span className="w-3 h-3 rounded-full bg-status-available mr-2 border border-status-available-text/30"></span> Available</div>
            <div className="flex items-center"><span className="w-3 h-3 rounded-full bg-status-occupied mr-2 border border-status-occupied-text/30"></span> Occupied</div>
            <div className="flex items-center"><span className="w-3 h-3 rounded-full bg-status-reserved mr-2 border border-status-reserved-text/30"></span> Reserved</div>
          </div>
        </div>
        
        <div className="flex-1 p-8 overflow-y-auto bg-[radial-gradient(#e5e7eb_1px,transparent_1px)] [background-size:20px_20px]">
          {loading ? (
            <div className="h-64 flex items-center justify-center text-cafe-accent font-bold text-lg animate-pulse">
              Loading Floor Plan...
            </div>
          ) : (
            <>
              {/* Indoor Area */}
              <div className="mb-10">
                <h3 className="text-sm font-bold text-gray-400 uppercase tracking-widest mb-4">Indoor Area</h3>
                <div className="grid grid-cols-4 gap-6">
                  {tables.filter(t => t.area === 'Indoor').map(renderTable)}
                </div>
              </div>

              {/* Outdoor Area */}
              <div className="mb-10">
                <h3 className="text-sm font-bold text-gray-400 uppercase tracking-widest mb-4">Outdoor Patio</h3>
                <div className="grid grid-cols-4 gap-6">
                  {tables.filter(t => t.area === 'Outdoor').map(renderTable)}
                </div>
              </div>

              {/* Smoking Area */}
              <div>
                <h3 className="text-sm font-bold text-gray-400 uppercase tracking-widest mb-4">Smoking Lounge</h3>
                <div className="grid grid-cols-4 gap-6">
                  {tables.filter(t => t.area === 'Smoking').map(renderTable)}
                </div>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
}
