CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE health_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES users(id),
    age INTEGER,
    gender TEXT,
    height_cm NUMERIC,
    weight_kg NUMERIC,
    daily_water_goal_ml INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE conditions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE user_conditions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    condition_id UUID NOT NULL REFERENCES conditions(id),
    UNIQUE(user_id, condition_id)
);

CREATE TABLE risk_assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    score INTEGER,
    risk_level TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE parameter_definitions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    unit TEXT,
    data_type TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE monitoring_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    risk_score INTEGER,
    risk_level TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE parameter_values (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES monitoring_sessions(id),
    parameter_id UUID NOT NULL REFERENCES parameter_definitions(id),
    value_string TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE alert_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parameter_id UUID NOT NULL REFERENCES parameter_definitions(id),
    operator TEXT NOT NULL,
    threshold_value TEXT NOT NULL,
    severity TEXT NOT NULL,
    message TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE TABLE alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    rule_id UUID NOT NULL REFERENCES alert_rules(id),
    severity TEXT NOT NULL,
    message TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE recommendation_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rule_id UUID NOT NULL UNIQUE REFERENCES alert_rules(id),
    message TEXT NOT NULL
);

CREATE TABLE educational_content (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    content TEXT NOT NULL,
    published BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX ON users(email);
CREATE INDEX ON health_profiles(user_id);
CREATE INDEX ON user_conditions(user_id);
CREATE INDEX ON risk_assessments(user_id);
CREATE INDEX ON monitoring_sessions(user_id, created_at DESC);
CREATE INDEX ON parameter_values(session_id);
CREATE INDEX ON alerts(user_id);
CREATE INDEX ON alerts(status);
CREATE INDEX ON educational_content(category);
CREATE INDEX ON recommendation_templates(rule_id);

INSERT INTO conditions(name) VALUES
('Diabetes'),
('Kidney Disease'),
('Recurrent UTI'),
('Pregnancy')
ON CONFLICT DO NOTHING;

INSERT INTO parameter_definitions(name, unit, data_type) VALUES
('Water Intake', 'ml', 'NUMBER'),
('Urination Frequency', 'count/day', 'NUMBER'),
('Pain Level', '0-10', 'NUMBER'),
('Urine Color', NULL, 'ENUM'),
('Temperature', 'deg C', 'NUMBER'),
('Medication Taken', NULL, 'BOOLEAN')
ON CONFLICT DO NOTHING;

INSERT INTO alert_rules(parameter_id, operator, threshold_value, severity, message)
SELECT id, 'LT', '1500', 'MEDIUM', 'Low hydration detected.' FROM parameter_definitions WHERE name = 'Water Intake'
UNION ALL
SELECT id, 'GT', '38', 'HIGH', 'Possible infection detected.' FROM parameter_definitions WHERE name = 'Temperature'
UNION ALL
SELECT id, 'GT', '7', 'HIGH', 'High pain level recorded.' FROM parameter_definitions WHERE name = 'Pain Level'
UNION ALL
SELECT id, 'EQ', 'Cloudy', 'MEDIUM', 'Cloudy urine detected.' FROM parameter_definitions WHERE name = 'Urine Color';

INSERT INTO recommendation_templates(rule_id, message)
SELECT id, 'Increase water intake gradually and monitor urine color during the day.' FROM alert_rules WHERE message = 'Low hydration detected.'
UNION ALL
SELECT id, 'Check temperature again, watch for fever or back pain, and contact a clinician if symptoms persist.' FROM alert_rules WHERE message = 'Possible infection detected.'
UNION ALL
SELECT id, 'Record pain patterns and seek medical advice if severe pain continues.' FROM alert_rules WHERE message = 'High pain level recorded.'
UNION ALL
SELECT id, 'Hydrate, monitor for odor or pain, and consider a medical consultation if cloudiness continues.' FROM alert_rules WHERE message = 'Cloudy urine detected.';

INSERT INTO educational_content(title, category, content, published) VALUES
('What Is a UTI?', 'What Is UTI', 'A urinary tract infection happens when bacteria grow in the urinary system. Early recognition and hydration habits can reduce complications.', true),
('Symptoms to Watch', 'Symptoms', 'Burning urination, urgency, cloudy urine, fever, and back pain can indicate a urinary tract infection or related concern.', true),
('Hydration Habits', 'Hydration', 'Consistent water intake helps dilute urine and supports urinary tract health. Track intake against your daily goal.', true),
('When To See a Doctor', 'When To See A Doctor', 'Seek clinical care for fever, blood in urine, back pain, pregnancy, kidney disease, or symptoms that worsen or do not improve.', true);
