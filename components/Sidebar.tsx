


import React from 'react';
import { Page } from '../types';

interface IconProps { className?: string; }
// Clean, semantic outline icons (Heroicons-like), matching each page
const DashboardIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M3 12l9-9 9 9M4.5 10.5V21h15V10.5" />
  </svg>
);
const TodoIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 11l3 3L20 6" />
    <rect x="3" y="4" width="14" height="16" rx="2" ry="2" strokeWidth="2" />
  </svg>
);
const NotesIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 6h8M8 10h8M8 14h5" />
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M5 3h10l4 4v14a2 2 0 01-2 2H5a2 2 0 01-2-2V5a2 2 0 012-2z" />
  </svg>
);
const ProblemSolverIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 3v4m0 10v4m7-7h-4M9 12H5m9.192-5.192l2.828-2.828M6.98 17.02l-2.828 2.828M17.02 17.02l2.828 2.828M6.98 6.98L4.152 4.152" />
  </svg>
);
const DailyChallengeIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 7l7-4 7 4-7 4-7-4zm0 10l7-4 7 4" />
  </svg>
);
const ExamIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3M5 8h14v12a2 2 0 01-2 2H7a2 2 0 01-2-2V8z" />
  </svg>
);
const TimerIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 8v4l3 3" />
    <circle cx="12" cy="13" r="9" strokeWidth="2" />
  </svg>
);
const PeriodicTableIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M6 2h12v6H6zM6 10h5v12H6zM13 10h5v5h-5zM13 17h5v5h-5z" />
  </svg>
);
const CalculatorIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <rect x="4" y="3" width="16" height="18" rx="2" ry="2" strokeWidth="2" />
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7h8M8 11h2m0 4h0m4-4h2m0 4h0" />
  </svg>
);
const UnitConverterIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M7 8h10M17 8l-3-3m3 3l-3 3M7 16h10M7 16l3-3m-3 3l3 3" />
  </svg>
);
const EquationBalancerIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 4v2m-7 4l7 3 7-3M5 10l-2 4h6l-2-4m12 0l-2 4h6l-2-4M12 6v12" />
  </svg>
);
const SettingsIcon: React.FC<IconProps> = ({ className }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 8a4 4 0 100 8 4 4 0 000-8zm8.94 4a7.963 7.963 0 01-.34 2.24l2.03 1.58-2 3.46-2.39-1a7.978 7.978 0 01-3.88 2.25l-.36 2.54H9.99l-.36-2.54a7.978 7.978 0 01-3.88-2.25l-2.39 1-2-3.46 2.03-1.58A7.963 7.963 0 013.06 12c0-.77.11-1.52.31-2.24L1.34 8.18l2-3.46 2.39 1A7.978 7.978 0 019.61 3.47l.38-2.47h4.02l.38 2.47a7.978 7.978 0 013.88 2.25l2.39-1 2 3.46-2.03 1.58c.2.72.31 1.47.31 2.24z" />
  </svg>
);


const navItems = [
    { id: Page.Dashboard, icon: DashboardIcon },
    { id: Page.TodoList, icon: TodoIcon },
    { id: Page.SubjectNotes, icon: NotesIcon },
    { id: Page.ProblemSolver, icon: ProblemSolverIcon },
    { id: Page.DailyChallenge, icon: DailyChallengeIcon },
    { id: Page.ExamTracker, icon: ExamIcon },
    { id: Page.PomodoroTimer, icon: TimerIcon },
    { id: Page.PeriodicTable, icon: PeriodicTableIcon },
    { id: Page.Calculator, icon: CalculatorIcon },
    { id: Page.UnitConverter, icon: UnitConverterIcon },
    { id: Page.EquationBalancer, icon: EquationBalancerIcon },
];

interface SidebarProps {
  activePage: Page;
  setActivePage: (page: Page) => void;
  isOpen: boolean;
  setIsOpen: (isOpen: boolean) => void;
}

const NavButton: React.FC<{ item: { id: Page, icon: React.FC<IconProps> }, activePage: Page, onClick: () => void }> = ({ item, activePage, onClick }) => (
    <button
      onClick={onClick}
      className={`w-full flex items-center gap-3.5 px-3 py-2.5 rounded-lg text-left text-[15px] font-medium transition-all duration-200 ${
        activePage === item.id
          ? 'bg-brand-surface-light text-brand-text-primary'
          : 'text-brand-text-secondary hover:bg-brand-surface-light/50 hover:text-brand-text-primary'
      }`}
    >
      <item.icon className="w-5 h-5" />
      <span>{item.id}</span>
    </button>
);


const Sidebar: React.FC<SidebarProps> = ({ activePage, setActivePage, isOpen, setIsOpen }) => {
  const handleNavClick = (page: Page) => {
    setActivePage(page);
    // Close sidebar on mobile after navigation
    if (window.innerWidth < 1024) {
    setIsOpen(false);
    }
  };
  
  return (
    <>
      {/* Mobile overlay */}
      <div 
        className={`fixed inset-0 bg-black/60 z-40 lg:hidden transition-opacity duration-300 ${
          isOpen ? 'opacity-100' : 'opacity-0 pointer-events-none'
        }`} 
        onClick={() => setIsOpen(false)} 
        aria-hidden="true"
      />
      
      {/* Sidebar */}
      <aside className={`
        fixed lg:relative inset-y-0 left-0 z-50 w-64 sm:w-72 bg-brand-bg border-r border-brand-border 
        flex flex-col p-4 transform transition-transform duration-300 ease-in-out lg:translate-x-0
        ${isOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0'}
        ${isOpen ? 'flex' : 'hidden lg:flex'}
      `}>
        {/* Header for mobile */}
        <div className="lg:hidden flex items-center justify-between mb-6 pb-4 border-b border-brand-border">
          <h2 className="text-lg font-bold text-brand-text-primary">Menu</h2>
          <button 
            onClick={() => setIsOpen(false)}
            className="p-2 text-brand-text-secondary hover:text-brand-text-primary hover:bg-brand-surface-light rounded-lg transition-colors"
          >
            <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>

        {/* Navigation */}
        <nav className="flex-1 space-y-2 overflow-y-auto custom-scrollbar">
            <ul className="space-y-1">
            {navItems.map((item) => (
              <li key={item.id}>
                <NavButton 
                  item={item} 
                  activePage={activePage} 
                  onClick={() => handleNavClick(item.id)} 
                />
              </li>
            ))}
            </ul>
        </nav>

        {/* Settings at bottom */}
        <div className="mt-auto pt-4 border-t border-brand-border">
          <NavButton 
            item={{ id: Page.Settings, icon: SettingsIcon }} 
            activePage={activePage} 
            onClick={() => handleNavClick(Page.Settings)} 
          />
        </div>
      </aside>
    </>
  );
};

export default Sidebar;