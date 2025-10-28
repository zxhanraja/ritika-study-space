-- =====================================================
-- Ritika's Study Space - Complete Database Schema
-- CLEAN VERSION (Safe to run multiple times)
-- =====================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- DROP EXISTING OBJECTS FIRST
-- =====================================================

DROP VIEW IF EXISTS study_stats CASCADE;
DROP VIEW IF EXISTS due_cards CASCADE;
DROP VIEW IF EXISTS upcoming_exams CASCADE;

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

-- =====================================================
-- RLS - DISABLED FOR SINGLE USER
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

-- =====================================================
-- SAMPLE DATA (RUNS SAFELY)
-- =====================================================

-- Insert sample subjects
INSERT INTO subjects (name) 
SELECT 'Mathematics' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Mathematics')
UNION ALL SELECT 'Physics' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Physics')
UNION ALL SELECT 'Chemistry' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Chemistry')
UNION ALL SELECT 'Biology' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Biology')
UNION ALL SELECT 'Computer Science' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Science')
UNION ALL SELECT 'English' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'English')
UNION ALL SELECT 'History' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'History')
UNION ALL SELECT 'Geography' 
WHERE NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Geography');

-- Insert sample profile
INSERT INTO profiles (username, avatar_url) 
SELECT 'Ritika', 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjQiIGhlaWdodD0iNjQiIHZpZXdCb3g9IjAgMCA2NCA2NCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iMzIiIGN5PSIzMiIgcj0iMzIiIGZpbGw9InVybCgjZ3JhZGllbnQwKSIvPgo8Y2lyY2xlIGN4PSIzMiIgY3k9IjI0IiByPSIxMiIgZmlsbD0iIzAwMDAwMCIvPgo8cGF0aCBkPSJNMTYgNTJDMjQgNDggNDAgNDggNDggNTJWNjRIMTZWNTRaIiBmaWxsPSIjMDAwMDAwIi8+CjxkZWZzPgo8bGluZWFyR3JhZGllbnQgaWQ9ImdyYWRpZW50MCIgeDE9IjAiIHkxPSIwIiB4Mj0iNjQiIHkyPSI2NCIgZ3JhZGllbnRVbml0cz0idXNlclNwYWNlT25Vc2UiPgo8c3RvcCBzdG9wLWNvbG9yPSIjRkZEMDAwIi8+CjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iI0ZGNzAwMCIvPgo8L2xpbmVhckdyYWRpZW50Pgo8L2RlZnM+Cjwvc3ZnPgo=' 
WHERE NOT EXISTS (SELECT 1 FROM profiles WHERE username = 'Ritika');

-- =====================================================
-- VIEWS
-- =====================================================

-- View for upcoming exams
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
    (SELECT COUNT(*) FROM cards WHERE due_date <= NOW()) as due_cards;

-- =====================================================
-- FUNCTIONS FOR SPACED REPETITION
-- =====================================================

CREATE OR REPLACE FUNCTION update_card_review(
    card_id INTEGER,
    quality INTEGER
)
RETURNS VOID AS $$
DECLARE
    card_record RECORD;
    new_interval INTEGER;
    new_ease_factor DECIMAL(3,2);
    new_due_date TIMESTAMP WITH TIME ZONE;
BEGIN
    SELECT interval, ease_factor INTO card_record
    FROM cards 
    WHERE id = card_id;
    
    new_ease_factor := card_record.ease_factor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    
    IF new_ease_factor < 1.3 THEN
        new_ease_factor := 1.3;
    END IF;
    
    IF quality < 3 THEN
        new_interval := 1;
    ELSE
        IF card_record.interval = 0 THEN
            new_interval := 1;
        ELSIF card_record.interval = 1 THEN
            new_interval := 6;
        ELSE
            new_interval := ROUND(card_record.interval * new_ease_factor);
        END IF;
    END IF;
    
    new_due_date := NOW() + (new_interval || ' days')::INTERVAL;
    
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

CREATE OR REPLACE FUNCTION update_exam_progress()
RETURNS TRIGGER AS $$
BEGIN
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

DROP TRIGGER IF EXISTS trigger_update_exam_progress ON exams;
CREATE TRIGGER trigger_update_exam_progress
    BEFORE INSERT OR UPDATE ON exams
    FOR EACH ROW
    EXECUTE FUNCTION update_exam_progress();

-- =====================================================
-- COMMENTS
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




