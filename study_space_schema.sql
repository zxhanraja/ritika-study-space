-- =====================================================
-- Ritika's Study Space - Complete Database Schema
-- =====================================================
-- This SQL script creates all tables needed for the study space application
-- Compatible with PostgreSQL/Supabase

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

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
-- INDEXES FOR PERFORMANCE
-- =====================================================

-- Tasks indexes
CREATE INDEX IF NOT EXISTS idx_tasks_subject ON tasks(subject);
CREATE INDEX IF NOT EXISTS idx_tasks_completed ON tasks(completed);
CREATE INDEX IF NOT EXISTS idx_tasks_created_at ON tasks(created_at DESC);

-- Exams indexes
CREATE INDEX IF NOT EXISTS idx_exams_date ON exams(date);
CREATE INDEX IF NOT EXISTS idx_exams_start_date ON exams(start_date);

-- Problems indexes
CREATE INDEX IF NOT EXISTS idx_problems_subject ON problems(subject);
CREATE INDEX IF NOT EXISTS idx_problems_topic ON problems(topic);
CREATE INDEX IF NOT EXISTS idx_problems_status ON problems(status);
CREATE INDEX IF NOT EXISTS idx_problems_bookmarked ON problems(is_bookmarked);

-- Cards indexes
CREATE INDEX IF NOT EXISTS idx_cards_deck_id ON cards(deck_id);
CREATE INDEX IF NOT EXISTS idx_cards_due_date ON cards(due_date);
CREATE INDEX IF NOT EXISTS idx_cards_deck_due ON cards(deck_id, due_date);

-- Formulas indexes
CREATE INDEX IF NOT EXISTS idx_formulas_subject ON formulas(subject);
CREATE INDEX IF NOT EXISTS idx_formulas_topic ON formulas(topic);

-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =====================================================

-- Disable RLS for single-user application (no authentication needed)
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE subjects DISABLE ROW LEVEL SECURITY;
ALTER TABLE tasks DISABLE ROW LEVEL SECURITY;
ALTER TABLE exams DISABLE ROW LEVEL SECURITY;
ALTER TABLE doubts DISABLE ROW LEVEL SECURITY;
ALTER TABLE problems DISABLE ROW LEVEL SECURITY;
ALTER TABLE decks DISABLE ROW LEVEL SECURITY;
ALTER TABLE cards DISABLE ROW LEVEL SECURITY;
ALTER TABLE formulas DISABLE ROW LEVEL SECURITY;

-- =====================================================
-- SAMPLE DATA (OPTIONAL)
-- =====================================================

-- Insert sample subjects (only if not exists)
INSERT INTO subjects (name) 
SELECT 'Mathematics' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Mathematics')
UNION SELECT 'Physics' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Physics')
UNION SELECT 'Chemistry' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Chemistry')
UNION SELECT 'Biology' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Biology')
UNION SELECT 'Computer Science' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Science')
UNION SELECT 'English' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'English')
UNION SELECT 'History' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'History')
UNION SELECT 'Geography' WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Geography');

-- Insert sample profile (only if not exists)
INSERT INTO profiles (username, avatar_url) 
SELECT 'Ritika', 'https://via.placeholder.com/150' 
WHERE NOT EXISTS (SELECT 1 FROM profiles WHERE username = 'Ritika');

-- Insert sample data only if tables are empty (comment out if you want to avoid duplicates)
-- Uncomment below if you want sample data

/*
-- Insert sample tasks
INSERT INTO tasks (text, subject, completed) VALUES 
    ('Complete calculus homework', 'Mathematics', false),
    ('Review physics formulas', 'Physics', false),
    ('Prepare for chemistry test', 'Chemistry', true);

-- Insert sample exam
INSERT INTO exams (name, date, start_date, progress) VALUES 
    ('Final Mathematics Exam', '2024-06-15', '2024-05-01', 25),
    ('Physics Midterm', '2024-04-20', '2024-04-01', 60);

-- Insert sample problem
INSERT INTO problems (question, subject, topic, status) VALUES 
    ('Solve: 2x + 5 = 13', 'Mathematics', 'Linear Equations', 'unsolved'),
    ('What is the speed of light?', 'Physics', 'Optics', 'correct');

-- Insert sample deck
INSERT INTO decks (name, subject) VALUES 
    ('Physics Formulas', 'Physics'),
    ('Math Theorems', 'Mathematics');

-- Insert sample cards
INSERT INTO cards (deck_id, front, back, due_date, interval, ease_factor) VALUES 
    (1, 'What is Newton''s First Law?', 'An object at rest stays at rest, and an object in motion stays in motion unless acted upon by an external force.', NOW(), 1, 2.5),
    (1, 'What is the formula for kinetic energy?', 'KE = 1/2 * m * v²', NOW(), 1, 2.5),
    (2, 'What is the Pythagorean theorem?', 'a² + b² = c²', NOW(), 1, 2.5);

-- Insert sample formulas
INSERT INTO formulas (subject, topic, formula_text, description) VALUES 
    ('Physics', 'Kinematics', 'v = u + at', 'Final velocity equals initial velocity plus acceleration times time'),
    ('Mathematics', 'Algebra', 'ax² + bx + c = 0', 'Standard form of quadratic equation'),
    ('Chemistry', 'Stoichiometry', 'n = m/M', 'Number of moles equals mass divided by molar mass');
*/

-- =====================================================
-- USEFUL VIEWS
-- =====================================================

-- View for upcoming exams
DROP VIEW IF EXISTS upcoming_exams;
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
DROP VIEW IF EXISTS due_cards;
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
DROP VIEW IF EXISTS study_stats;
CREATE VIEW study_stats AS
SELECT 
    (SELECT COUNT(*) FROM tasks) as total_tasks,
    (SELECT COUNT(*) FROM tasks WHERE completed = TRUE) as completed_tasks,
    (SELECT COUNT(*) FROM problems) as total_problems,
    (SELECT COUNT(*) FROM problems WHERE status = 'correct') as solved_problems,
    (SELECT COUNT(*) FROM decks) as total_decks,
    (SELECT COUNT(*) FROM cards) as total_cards,
    (SELECT COUNT(*) FROM cards WHERE due_date <= NOW()) as due_cards;

-- =====================================================
-- FUNCTIONS FOR SPACED REPETITION
-- =====================================================

-- Function to update card after review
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

-- =====================================================
-- TRIGGERS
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

COMMENT ON COLUMN cards.interval IS 'Days until next review (for spaced repetition)';
COMMENT ON COLUMN cards.ease_factor IS 'Difficulty multiplier for interval calculation';
COMMENT ON COLUMN cards.due_date IS 'When this card should be reviewed next';
COMMENT ON COLUMN exams.progress IS 'Preparation progress percentage (0-100)';

-- =====================================================
-- END OF SCHEMA
-- =====================================================

-- To apply this schema to your Supabase database:
-- 1. Copy this entire script
-- 2. Go to your Supabase dashboard
-- 3. Navigate to SQL Editor
-- 4. Paste and execute this script
-- 5. Verify tables are created in the Table Editor

-- For production use, consider:
-- 1. Adding proper RLS policies
-- 2. Setting up database backups
-- 3. Adding data validation constraints
-- 4. Implementing audit logging
-- 5. Adding indexes based on your query patterns
