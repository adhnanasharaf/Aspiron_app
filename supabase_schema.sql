-- ==============================================================================
-- ASPIRON KERALA PSC HEALTH INSPECTOR - COMPLETE ALL-IN-ONE SUPABASE SETUP
-- ==============================================================================

-- 1. BATCHES TABLE
CREATE TABLE IF NOT EXISTS batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) UNIQUE NOT NULL, -- e.g. 'HI-REG-2026'
    name VARCHAR(255) NOT NULL,       -- e.g. 'Kerala PSC Health Inspector Regular 2026'
    description TEXT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. SYLLABUS MODULES TABLE (5 PSC Units)
CREATE TABLE IF NOT EXISTS modules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    batch_id UUID REFERENCES batches(id) ON DELETE CASCADE,
    unit_number INT NOT NULL CHECK (unit_number >= 1),
    title VARCHAR(255) NOT NULL,
    title_ml VARCHAR(255),            -- Malayalam Unicode title
    description TEXT,
    order_index INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. VIDEO LECTURES & CLASSES TABLE
CREATE TABLE IF NOT EXISTS lectures (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id UUID REFERENCES modules(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    title_ml VARCHAR(255),            -- Malayalam Unicode title
    duration_seconds INT NOT NULL DEFAULT 0,
    video_url TEXT NOT NULL,          -- HLS m3u8 URL or MP4 direct link
    video_type VARCHAR(20) DEFAULT 'hls', -- 'hls' or 'mp4'
    pdf_url TEXT,                     -- Associated lecture notes / PDF URL
    order_index INT DEFAULT 0,
    is_free_preview BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. STUDENTS TABLE
CREATE TABLE IF NOT EXISTS students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255),
    roll_number VARCHAR(50) UNIQUE,
    enrolled_batch_id UUID REFERENCES batches(id) ON DELETE SET NULL,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'expired')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. ACTIVE SESSIONS & DEVICE FINGERPRINT TABLE
CREATE TABLE IF NOT EXISTS active_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    device_id VARCHAR(255) NOT NULL,
    device_model VARCHAR(100),
    os_version VARCHAR(50),
    ip_address VARCHAR(50),
    session_token TEXT NOT NULL,
    last_heartbeat_at TIMESTAMPTZ DEFAULT NOW(),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_active_sessions_student ON active_sessions(student_id, is_active);

-- 6. QUESTION BANK TABLE (Bilingual PSC Questions)
CREATE TABLE IF NOT EXISTS questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    unit_number INT NOT NULL CHECK (unit_number >= 1),
    topic VARCHAR(150),
    question_en TEXT NOT NULL,
    question_ml TEXT NOT NULL,        -- Malayalam question text
    options JSONB NOT NULL,           -- Array of 4 options [{"en": "...", "ml": "..."}]
    correct_option_index INT NOT NULL CHECK (correct_option_index BETWEEN 0 AND 3),
    explanation_en TEXT,
    explanation_ml TEXT,              -- Detailed Malayalam explanation
    difficulty VARCHAR(20) DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. QUIZZES & MOCK EXAMS TABLE
CREATE TABLE IF NOT EXISTS quizzes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    batch_id UUID REFERENCES batches(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INT NOT NULL DEFAULT 75,
    total_marks NUMERIC(5, 2) NOT NULL DEFAULT 100.0,
    positive_mark NUMERIC(4, 2) NOT NULL DEFAULT 1.0,
    negative_mark NUMERIC(4, 2) NOT NULL DEFAULT 0.33,
    pass_percentage NUMERIC(5, 2) DEFAULT 40.0,
    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    is_published BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. QUIZ QUESTIONS LINK TABLE
CREATE TABLE IF NOT EXISTS quiz_questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quiz_id UUID REFERENCES quizzes(id) ON DELETE CASCADE,
    question_id UUID REFERENCES questions(id) ON DELETE CASCADE,
    order_index INT DEFAULT 0,
    UNIQUE(quiz_id, question_id)
);

-- 9. STUDENT EXAM ATTEMPTS TABLE
CREATE TABLE IF NOT EXISTS student_quiz_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    quiz_id UUID REFERENCES quizzes(id) ON DELETE CASCADE,
    score NUMERIC(5, 2) NOT NULL DEFAULT 0.0,
    correct_count INT NOT NULL DEFAULT 0,
    incorrect_count INT NOT NULL DEFAULT 0,
    skipped_count INT NOT NULL DEFAULT 0,
    time_taken_seconds INT NOT NULL DEFAULT 0,
    cheating_violations_count INT NOT NULL DEFAULT 0,
    submitted_at TIMESTAMPTZ DEFAULT NOW()
);

-- 10. SECURITY & PIRACY AUDIT LOGS
CREATE TABLE IF NOT EXISTS security_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID REFERENCES students(id) ON DELETE SET NULL,
    event_type VARCHAR(50) NOT NULL,
    details TEXT,
    device_info JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- DISABLE ROW LEVEL SECURITY (RLS) FOR DEVELOPMENT & TESTING
-- ==============================================================================
ALTER TABLE batches DISABLE ROW LEVEL SECURITY;
ALTER TABLE modules DISABLE ROW LEVEL SECURITY;
ALTER TABLE lectures DISABLE ROW LEVEL SECURITY;
ALTER TABLE students DISABLE ROW LEVEL SECURITY;
ALTER TABLE active_sessions DISABLE ROW LEVEL SECURITY;
ALTER TABLE questions DISABLE ROW LEVEL SECURITY;
ALTER TABLE quizzes DISABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_questions DISABLE ROW LEVEL SECURITY;
ALTER TABLE student_quiz_attempts DISABLE ROW LEVEL SECURITY;
ALTER TABLE security_logs DISABLE ROW LEVEL SECURITY;
