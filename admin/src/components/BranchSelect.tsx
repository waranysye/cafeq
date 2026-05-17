'use client';
import { useState, useEffect } from 'react';

export default function BranchSelect() {
  const [selected, setSelected] = useState('CafeQ Dago');

  useEffect(() => {
    const saved = localStorage.getItem('selectedBranch');
    if (saved) {
      setSelected(saved);
    } else {
      localStorage.setItem('selectedBranch', 'CafeQ Dago');
    }
  }, []);

  const handleChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const val = e.target.value;
    setSelected(val);
    localStorage.setItem('selectedBranch', val);
    window.dispatchEvent(new Event('branchChanged'));
  };

  return (
    <div className="relative">
      <select 
        value={selected}
        onChange={handleChange}
        className="appearance-none bg-cafe-surface border-none text-cafe-dark text-sm font-bold py-2.5 pl-4 pr-10 rounded-xl focus:ring-2 focus:ring-cafe-accent outline-none cursor-pointer"
      >
        <option>CafeQ Kemang</option>
        <option>CafeQ Sudirman</option>
        <option>CafeQ Dago</option>
      </select>
      <svg className="w-4 h-4 absolute right-3 top-3 text-cafe-dark pointer-events-none" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 9l-7 7-7-7"></path></svg>
    </div>
  );
}
