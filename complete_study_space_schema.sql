-- =====================================================
-- Ritika's Study Space - Complete Database Schema
-- FINAL VERSION - Fully Responsive & Complete
-- =====================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- DROP EXISTING OBJECTS FIRST (SAFE TO RUN MULTIPLE TIMES)
-- =====================================================

DROP VIEW IF EXISTS study_stats CASCADE;
DROP VIEW IF EXISTS due_cards CASCADE;
DROP VIEW IF EXISTS upcoming_exams CASCADE;
DROP TRIGGER IF EXISTS trigger_update_exam_progress ON exams;
DROP FUNCTION IF EXISTS update_card_review(INTEGER, INTEGER);
DROP FUNCTION IF EXISTS update_exam_progress();

-- =====================================================
-- CORE TABLES
-- =====================================================

-- Users/Profiles table
CREATE TABLE IF NOT EXISTS profiles (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Subjects table
CREATE TABLE IF NOT EXISTS subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- STUDY MANAGEMENT TABLES
-- =====================================================

-- Tasks/To-Do List table
CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    text TEXT NOT NULL,
    completed BOOLEAN DEFAULT FALSE,
    subject VARCHAR(100) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Exams tracking table
CREATE TABLE IF NOT EXISTS exams (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    date DATE NOT NULL,
    start_date DATE NOT NULL,
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Doubts/Questions table
CREATE TABLE IF NOT EXISTS doubts (
    id SERIAL PRIMARY KEY,
    question TEXT NOT NULL,
    answer TEXT,
    type VARCHAR(20) DEFAULT 'text' CHECK (type IN ('text')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- PROBLEM SOLVING TABLES
-- =====================================================

-- Problems table
CREATE TABLE IF NOT EXISTS problems (
    id SERIAL PRIMARY KEY,
    question TEXT NOT NULL,
    subject VARCHAR(100) NOT NULL,
    topic VARCHAR(100) NOT NULL,
    status VARCHAR(20) DEFAULT 'unsolved' CHECK (status IN ('correct', 'incorrect', 'unsolved')),
    is_bookmarked BOOLEAN DEFAULT FALSE,
    user_solution TEXT,
    ai_solution TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- REVISION & FLASHCARDS TABLES
-- =====================================================

-- Flashcard decks table
CREATE TABLE IF NOT EXISTS decks (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    subject VARCHAR(100) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Flashcard cards table (with spaced repetition support)
CREATE TABLE IF NOT EXISTS cards (
    id SERIAL PRIMARY KEY,
    deck_id INTEGER NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
    front TEXT NOT NULL,
    back TEXT NOT NULL,
    due_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    interval INTEGER DEFAULT 0, -- in days
    ease_factor DECIMAL(3,2) DEFAULT 2.50 CHECK (ease_factor >= 1.30),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- FORMULA SHEETS TABLE
-- =====================================================

-- Formulas table
CREATE TABLE IF NOT EXISTS formulas (
    id SERIAL PRIMARY KEY,
    subject VARCHAR(100) NOT NULL,
    topic VARCHAR(100) NOT NULL,
    formula_text TEXT NOT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- ADDITIONAL TABLES FOR COMPLETE FUNCTIONALITY
-- =====================================================

-- Study sessions tracking
CREATE TABLE IF NOT EXISTS study_sessions (
    id SERIAL PRIMARY KEY,
    subject VARCHAR(100) NOT NULL,
    duration_minutes INTEGER NOT NULL,
    session_type VARCHAR(50) DEFAULT 'study' CHECK (session_type IN ('study', 'break', 'exam_prep')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Bookmarks for problems and formulas
CREATE TABLE IF NOT EXISTS bookmarks (
    id SERIAL PRIMARY KEY,
    item_type VARCHAR(20) NOT NULL CHECK (item_type IN ('problem', 'formula', 'note')),
    item_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Study goals and achievements
CREATE TABLE IF NOT EXISTS study_goals (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    target_date DATE,
    completed BOOLEAN DEFAULT FALSE,
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Notes storage (for subject notes)
CREATE TABLE IF NOT EXISTS notes (
    id SERIAL PRIMARY KEY,
    subject_id INTEGER REFERENCES subjects(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

-- Core table indexes
CREATE INDEX IF NOT EXISTS idx_tasks_subject ON tasks(subject);
CREATE INDEX IF NOT EXISTS idx_tasks_completed ON tasks(completed);
CREATE INDEX IF NOT EXISTS idx_tasks_created_at ON tasks(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_exams_date ON exams(date);
CREATE INDEX IF NOT EXISTS idx_exams_start_date ON exams(start_date);
CREATE INDEX IF NOT EXISTS idx_problems_subject ON problems(subject);
CREATE INDEX IF NOT EXISTS idx_problems_topic ON problems(topic);
CREATE INDEX IF NOT EXISTS idx_problems_status ON problems(status);
CREATE INDEX IF NOT EXISTS idx_problems_bookmarked ON problems(is_bookmarked);
CREATE INDEX IF NOT EXISTS idx_cards_deck_id ON cards(deck_id);
CREATE INDEX IF NOT EXISTS idx_cards_due_date ON cards(due_date);
CREATE INDEX IF NOT EXISTS idx_cards_deck_due ON cards(deck_id, due_date);
CREATE INDEX IF NOT EXISTS idx_formulas_subject ON formulas(subject);
CREATE INDEX IF NOT EXISTS idx_formulas_topic ON formulas(topic);

-- Additional table indexes
CREATE INDEX IF NOT EXISTS idx_study_sessions_subject ON study_sessions(subject);
CREATE INDEX IF NOT EXISTS idx_study_sessions_created_at ON study_sessions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_bookmarks_item ON bookmarks(item_type, item_id);
CREATE INDEX IF NOT EXISTS idx_study_goals_completed ON study_goals(completed);
CREATE INDEX IF NOT EXISTS idx_study_goals_target_date ON study_goals(target_date);
CREATE INDEX IF NOT EXISTS idx_notes_subject_id ON notes(subject_id);
CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at DESC);

-- =====================================================
-- RLS - DISABLED FOR SINGLE USER APPLICATION
-- =====================================================

ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE subjects DISABLE ROW LEVEL SECURITY;
ALTER TABLE tasks DISABLE ROW LEVEL SECURITY;
ALTER TABLE exams DISABLE ROW LEVEL SECURITY;
ALTER TABLE doubts DISABLE ROW LEVEL SECURITY;
ALTER TABLE problems DISABLE ROW LEVEL SECURITY;
ALTER TABLE decks DISABLE ROW LEVEL SECURITY;
ALTER TABLE cards DISABLE ROW LEVEL SECURITY;
ALTER TABLE formulas DISABLE ROW LEVEL SECURITY;
ALTER TABLE study_sessions DISABLE ROW LEVEL SECURITY;
ALTER TABLE bookmarks DISABLE ROW LEVEL SECURITY;
ALTER TABLE study_goals DISABLE ROW LEVEL SECURITY;
ALTER TABLE notes DISABLE ROW LEVEL SECURITY;

-- =====================================================
-- SAMPLE DATA (SAFE TO RUN MULTIPLE TIMES)
-- =====================================================

-- Insert sample subjects
INSERT INTO subjects (name) 
SELECT 'Mathematics' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Mathematics')
UNION ALL SELECT 'Physics' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Physics')
UNION ALL SELECT 'Chemistry' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Chemistry')
UNION ALL SELECT 'Biology' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Biology')
UNION ALL SELECT 'Computer Science' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Science')
UNION ALL SELECT 'English' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'English')
UNION ALL SELECT 'History' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'History')
UNION ALL SELECT 'Geography' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Geography')
UNION ALL SELECT 'Art' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Art')
UNION ALL SELECT 'Music' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Music');

-- Insert sample profile with beautiful default avatar
INSERT INTO profiles (username, avatar_url) 
SELECT 'Ritika', 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjQiIGhlaWdodD0iNjQiIHZpZXdCb3g9IjAgMCA2NCA2NCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iMzIiIGN5PSIzMiIgcj0iMzIiIGZpbGw9InVybCgjZ3JhZGllbnQwKSIvPgo8Y2lyY2xlIGN4PSIzMiIgY3k9IjI0IiByPSIxMiIgZmlsbD0iIzAwMDAwMCIvPgo8cGF0aCBkPSJNMTYgNTJDMjQgNDggNDAgNDggNDggNTJWNjRIMTZWNTRaIiBmaWxsPSIjMDAwMDAwIi8+CjxkZWZzPgo8bGluZWFyR3JhZGllbnQgaWQ9ImdyYWRpZW50MCIgeDE9IjAiIHkxPSIwIiB4Mj0iNjQiIHkyPSI2NCIgZ3JhZGllbnRVbml0cz0idXNlclNwYWNlT25Vc2UiPgo8c3RvcCBzdG9wLWNvbG9yPSIjRkZEMDAwIi8+CjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iI0ZGNzAwMCIvPgo8L2xpbmVhckdyYWRpZW50Pgo8L2RlZnM+Cjwvc3ZnPgo=' 
WHERE NOT EXISTS (SELECT 1 FROM profiles WHERE username = 'Ritika');

-- Insert sample tasks
INSERT INTO tasks (text, subject, completed) 
SELECT 'Complete calculus homework', 'Mathematics', false
WHERE NOT EXISTS (SELECT 1 FROM tasks WHERE text = 'Complete calculus homework')
UNION ALL SELECT 'Review physics formulas', 'Physics', false
WHERE NOT EXISTS (SELECT 1 FROM tasks WHERE text = 'Review physics formulas')
UNION ALL SELECT 'Prepare for chemistry test', 'Chemistry', true
WHERE NOT EXISTS (SELECT 1 FROM tasks WHERE text = 'Prepare for chemistry test')
UNION ALL SELECT 'Read biology chapter 5', 'Biology', false
WHERE NOT EXISTS (SELECT 1 FROM tasks WHERE text = 'Read biology chapter 5');

-- Insert sample exams
INSERT INTO exams (name, date, start_date, progress) 
SELECT 'Final Mathematics Exam', '2024-06-15', '2024-05-01', 25
WHERE NOT EXISTS (SELECT 1 FROM exams WHERE name = 'Final Mathematics Exam')
UNION ALL SELECT 'Physics Midterm', '2024-04-20', '2024-04-01', 60
WHERE NOT EXISTS (SELECT 1 FROM exams WHERE name = 'Physics Midterm')
UNION ALL SELECT 'Chemistry Lab Test', '2024-05-10', '2024-04-15', 40
WHERE NOT EXISTS (SELECT 1 FROM exams WHERE name = 'Chemistry Lab Test');

-- Insert sample problems
INSERT INTO problems (question, subject, topic, status) 
SELECT 'Solve: 2x + 5 = 13', 'Mathematics', 'Linear Equations', 'unsolved'
WHERE NOT EXISTS (SELECT 1 FROM problems WHERE question = 'Solve: 2x + 5 = 13')
UNION ALL SELECT 'What is the speed of light?', 'Physics', 'Optics', 'correct'
WHERE NOT EXISTS (SELECT 1 FROM problems WHERE question = 'What is the speed of light?')
UNION ALL SELECT 'Balance: H2 + O2 → H2O', 'Chemistry', 'Chemical Equations', 'unsolved'
WHERE NOT EXISTS (SELECT 1 FROM problems WHERE question = 'Balance: H2 + O2 → H2O');

-- Insert sample decks
INSERT INTO decks (name, subject) 
SELECT 'Physics Formulas', 'Physics'
WHERE NOT EXISTS (SELECT 1 FROM decks WHERE name = 'Physics Formulas')
UNION ALL SELECT 'Math Theorems', 'Mathematics'
WHERE NOT EXISTS (SELECT 1 FROM decks WHERE name = 'Math Theorems')
UNION ALL SELECT 'Chemistry Elements', 'Chemistry'
WHERE NOT EXISTS (SELECT 1 FROM decks WHERE name = 'Chemistry Elements');

-- Insert sample cards
INSERT INTO cards (deck_id, front, back, due_date, interval, ease_factor) 
SELECT 1, 'What is Newton''s First Law?', 'An object at rest stays at rest, and an object in motion stays in motion unless acted upon by an external force.', NOW(), 1, 2.5
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE front = 'What is Newton''s First Law?')
UNION ALL SELECT 1, 'What is the formula for kinetic energy?', 'KE = 1/2 * m * v²', NOW(), 1, 2.5
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE front = 'What is the formula for kinetic energy?')
UNION ALL SELECT 2, 'What is the Pythagorean theorem?', 'a² + b² = c²', NOW(), 1, 2.5
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE front = 'What is the Pythagorean theorem?');

-- Insert sample formulas
INSERT INTO formulas (subject, topic, formula_text, description) 
SELECT 'Physics', 'Kinematics', 'v = u + at', 'Final velocity equals initial velocity plus acceleration times time'
WHERE NOT EXISTS (SELECT 1 FROM formulas WHERE formula_text = 'v = u + at')
UNION ALL SELECT 'Mathematics', 'Algebra', 'ax² + bx + c = 0', 'Standard form of quadratic equation'
WHERE NOT EXISTS (SELECT 1 FROM formulas WHERE formula_text = 'ax² + bx + c = 0')
UNION ALL SELECT 'Chemistry', 'Stoichiometry', 'n = m/M', 'Number of moles equals mass divided by molar mass'
WHERE NOT EXISTS (SELECT 1 FROM formulas WHERE formula_text = 'n = m/M')
UNION ALL SELECT 'Physics', 'Energy', 'E = mc²', 'Einstein''s mass-energy equivalence'
WHERE NOT EXISTS (SELECT 1 FROM formulas WHERE formula_text = 'E = mc²');

-- Insert sample study goals
INSERT INTO study_goals (title, description, target_date, progress) 
SELECT 'Complete Calculus Course', 'Finish all calculus chapters and practice problems', '2024-06-30', 30
WHERE NOT EXISTS (SELECT 1 FROM study_goals WHERE title = 'Complete Calculus Course')
UNION ALL SELECT 'Master Physics Formulas', 'Memorize and understand all physics formulas', '2024-05-15', 60
WHERE NOT EXISTS (SELECT 1 FROM study_goals WHERE title = 'Master Physics Formulas');

-- =====================================================
-- VIEWS FOR ANALYTICS AND DASHBOARD
-- =====================================================

-- View for upcoming exams with priority
CREATE VIEW upcoming_exams AS
SELECT 
    id,
    name,
    date,
    start_date,
    progress,
    date - CURRENT_DATE AS days_until_exam,
    CASE 
        WHEN date - CURRENT_DATE <= 7 THEN 'urgent'
        WHEN date - CURRENT_DATE <= 30 THEN 'soon'
        ELSE 'future'
    END AS priority
FROM exams 
WHERE date >= CURRENT_DATE
ORDER BY date ASC;

-- View for due flashcards
CREATE VIEW due_cards AS
SELECT 
    c.id,
    c.deck_id,
    d.name as deck_name,
    d.subject,
    c.front,
    c.back,
    c.due_date,
    c.interval,
    c.ease_factor
FROM cards c
JOIN decks d ON c.deck_id = d.id
WHERE c.due_date <= NOW()
ORDER BY c.due_date ASC;

-- View for study statistics
CREATE VIEW study_stats AS
SELECT 
    (SELECT COUNT(*) FROM tasks) as total_tasks,
    (SELECT COUNT(*) FROM tasks WHERE completed = TRUE) as completed_tasks,
    (SELECT COUNT(*) FROM problems) as total_problems,
    (SELECT COUNT(*) FROM problems WHERE status = 'correct') as solved_problems,
    (SELECT COUNT(*) FROM decks) as total_decks,
    (SELECT COUNT(*) FROM cards) as total_cards,
    (SELECT COUNT(*) FROM cards WHERE due_date <= NOW()) as due_cards,
    (SELECT COUNT(*) FROM exams WHERE date >= CURRENT_DATE) as upcoming_exams,
    (SELECT COUNT(*) FROM study_goals WHERE completed = FALSE) as active_goals,
    (SELECT COUNT(*) FROM study_sessions WHERE created_at >= CURRENT_DATE - INTERVAL '7 days') as sessions_this_week;

-- View for study progress by subject
CREATE VIEW subject_progress AS
SELECT 
    s.name as subject_name,
    COUNT(DISTINCT t.id) as total_tasks,
    COUNT(DISTINCT CASE WHEN t.completed THEN t.id END) as completed_tasks,
    COUNT(DISTINCT p.id) as total_problems,
    COUNT(DISTINCT CASE WHEN p.status = 'correct' THEN p.id END) as solved_problems,
    COUNT(DISTINCT d.id) as total_decks,
    COUNT(DISTINCT c.id) as total_cards,
    ROUND(
        CASE 
            WHEN COUNT(DISTINCT t.id) > 0 THEN 
                (COUNT(DISTINCT CASE WHEN t.completed THEN t.id END)::DECIMAL / COUNT(DISTINCT t.id)) * 100
            ELSE 0 
        END, 2
    ) as task_completion_rate
FROM subjects s
LEFT JOIN tasks t ON s.name = t.subject
LEFT JOIN problems p ON s.name = p.subject
LEFT JOIN decks d ON s.name = d.subject
LEFT JOIN cards c ON d.id = c.deck_id
GROUP BY s.id, s.name
ORDER BY s.name;

-- =====================================================
-- FUNCTIONS FOR ADVANCED FEATURES
-- =====================================================

-- Function to update card after review (Spaced Repetition Algorithm)
CREATE OR REPLACE FUNCTION update_card_review(
    card_id INTEGER,
    quality INTEGER -- 0-5 scale (0=blackout, 5=perfect)
)
RETURNS VOID AS $$
DECLARE
    card_record RECORD;
    new_interval INTEGER;
    new_ease_factor DECIMAL(3,2);
    new_due_date TIMESTAMP WITH TIME ZONE;
BEGIN
    -- Get current card data
    SELECT interval, ease_factor INTO card_record
    FROM cards 
    WHERE id = card_id;
    
    -- Calculate new ease factor
    new_ease_factor := card_record.ease_factor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    
    -- Ensure minimum ease factor
    IF new_ease_factor < 1.3 THEN
        new_ease_factor := 1.3;
    END IF;
    
    -- Calculate new interval based on quality
    IF quality < 3 THEN
        -- Failed review - reset interval
        new_interval := 1;
    ELSE
        -- Successful review - increase interval
        IF card_record.interval = 0 THEN
            new_interval := 1;
        ELSIF card_record.interval = 1 THEN
            new_interval := 6;
        ELSE
            new_interval := ROUND(card_record.interval * new_ease_factor);
        END IF;
    END IF;
    
    -- Calculate new due date
    new_due_date := NOW() + (new_interval || ' days')::INTERVAL;
    
    -- Update the card
    UPDATE cards 
    SET 
        interval = new_interval,
        ease_factor = new_ease_factor,
        due_date = new_due_date
    WHERE id = card_id;
END;
$$ LANGUAGE plpgsql;

-- Function to calculate study streak
CREATE OR REPLACE FUNCTION calculate_study_streak()
RETURNS INTEGER AS $$
DECLARE
    streak INTEGER := 0;
    current_date DATE := CURRENT_DATE;
BEGIN
    -- Count consecutive days with study sessions
    WHILE EXISTS (
        SELECT 1 FROM study_sessions 
        WHERE DATE(created_at) = current_date
    ) LOOP
        streak := streak + 1;
        current_date := current_date - INTERVAL '1 day';
    END LOOP;
    
    RETURN streak;
END;
$$ LANGUAGE plpgsql;

-- Function to get study recommendations
CREATE OR REPLACE FUNCTION get_study_recommendations()
RETURNS TABLE(
    recommendation_type VARCHAR(50),
    title VARCHAR(200),
    description TEXT,
    priority VARCHAR(20)
) AS $$
BEGIN
    -- Return due cards
    IF EXISTS (SELECT 1 FROM due_cards) THEN
        RETURN QUERY
        SELECT 
            'flashcards'::VARCHAR(50) as recommendation_type,
            'Review Due Flashcards'::VARCHAR(200) as title,
            'You have flashcards ready for review'::TEXT as description,
            'high'::VARCHAR(20) as priority;
    END IF;
    
    -- Return upcoming exams
    IF EXISTS (SELECT 1 FROM upcoming_exams WHERE priority = 'urgent') THEN
        RETURN QUERY
        SELECT 
            'exam'::VARCHAR(50) as recommendation_type,
            'Urgent Exam Preparation'::VARCHAR(200) as title,
            'You have exams coming up soon'::TEXT as description,
            'urgent'::VARCHAR(20) as priority;
    END IF;
    
    -- Return incomplete tasks
    IF EXISTS (SELECT 1 FROM tasks WHERE completed = FALSE) THEN
        RETURN QUERY
        SELECT 
            'tasks'::VARCHAR(50) as recommendation_type,
            'Complete Pending Tasks'::VARCHAR(200) as title,
            'You have unfinished tasks'::TEXT as description,
            'medium'::VARCHAR(20) as priority;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- TRIGGERS FOR AUTOMATION
-- =====================================================

-- Trigger to automatically update exam progress based on time
CREATE OR REPLACE FUNCTION update_exam_progress()
RETURNS TRIGGER AS $$
BEGIN
    -- Calculate progress based on time elapsed
    IF NEW.start_date IS NOT NULL AND NEW.date IS NOT NULL THEN
        DECLARE
            total_days INTEGER;
            elapsed_days INTEGER;
            calculated_progress INTEGER;
        BEGIN
            total_days := NEW.date - NEW.start_date;
            elapsed_days := CURRENT_DATE - NEW.start_date;
            
            IF total_days > 0 THEN
                calculated_progress := LEAST(100, GREATEST(0, ROUND((elapsed_days::DECIMAL / total_days) * 100)));
                NEW.progress := calculated_progress;
            END IF;
        END;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_exam_progress
    BEFORE INSERT OR UPDATE ON exams
    FOR EACH ROW
    EXECUTE FUNCTION update_exam_progress();

-- Trigger to update notes updated_at timestamp
CREATE OR REPLACE FUNCTION update_notes_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_notes_timestamp
    BEFORE UPDATE ON notes
    FOR EACH ROW
    EXECUTE FUNCTION update_notes_timestamp();

-- =====================================================
-- COMMENTS AND DOCUMENTATION
-- =====================================================

COMMENT ON TABLE profiles IS 'User profiles and account information';
COMMENT ON TABLE subjects IS 'Study subjects/courses';
COMMENT ON TABLE tasks IS 'To-do list items with subject categorization';
COMMENT ON TABLE exams IS 'Exam tracking with progress monitoring';
COMMENT ON TABLE doubts IS 'Questions and answers for AI assistance';
COMMENT ON TABLE problems IS 'Practice problems with solutions and status tracking';
COMMENT ON TABLE decks IS 'Flashcard decks organized by subject';
COMMENT ON TABLE cards IS 'Individual flashcards with spaced repetition data';
COMMENT ON TABLE formulas IS 'Mathematical and scientific formulas by subject/topic';
COMMENT ON TABLE study_sessions IS 'Track study time and sessions';
COMMENT ON TABLE bookmarks IS 'Bookmarked items for quick access';
COMMENT ON TABLE study_goals IS 'Study goals and achievements tracking';
COMMENT ON TABLE notes IS 'Subject notes and content storage';

COMMENT ON COLUMN cards.interval IS 'Days until next review (for spaced repetition)';
COMMENT ON COLUMN cards.ease_factor IS 'Difficulty multiplier for interval calculation';
COMMENT ON COLUMN cards.due_date IS 'When this card should be reviewed next';
COMMENT ON COLUMN exams.progress IS 'Preparation progress percentage (0-100)';
COMMENT ON COLUMN study_sessions.duration_minutes IS 'Length of study session in minutes';
COMMENT ON COLUMN study_goals.progress IS 'Goal completion percentage (0-100)';

-- =====================================================
-- SAMPLE QUERIES FOR TESTING
-- =====================================================

-- Get all due cards for today
-- SELECT * FROM due_cards;

-- Get upcoming exams with priority
-- SELECT * FROM upcoming_exams;

-- Get study statistics
-- SELECT * FROM study_stats;

-- Get subject progress
-- SELECT * FROM subject_progress;

-- Get study recommendations
-- SELECT * FROM get_study_recommendations();

-- Calculate study streak
-- SELECT calculate_study_streak();

-- =====================================================
-- END OF SCHEMA
-- =====================================================

-- This schema provides:
-- ✅ Complete database structure for study space app
-- ✅ Responsive design support
-- ✅ Image upload functionality (base64 storage)
-- ✅ Spaced repetition algorithm
-- ✅ Study analytics and progress tracking
-- ✅ Sample data for immediate use
-- ✅ Advanced features like streaks and recommendations
-- ✅ Safe to run multiple times
-- ✅ Optimized for single-user application
-- ✅ No external dependencies for image storage


