-- Stored Procedure: Create User
CREATE OR REPLACE PROCEDURE sp_create_user(
    p_username VARCHAR,
    p_email VARCHAR,
    p_password VARCHAR,
    p_role VARCHAR DEFAULT 'user',
    OUT user_id UUID,
    OUT message VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check if username exists
    IF EXISTS (SELECT 1 FROM users WHERE username = p_username) THEN
        user_id := NULL;
        message := 'Username already exists';
        RETURN;
    END IF;
    
    -- Check if email exists
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        user_id := NULL;
        message := 'Email already exists';
        RETURN;
    END IF;
    
    -- Insert new user
    INSERT INTO users (username, email, password_hash, role)
    VALUES (p_username, p_email, crypt(p_password, gen_salt('bf')), p_role)
    RETURNING id INTO user_id;
    
    message := 'User created successfully';
    
    -- Create default rooms for new user
    INSERT INTO rooms (name, type, floor, user_id) VALUES
    ('Living Room', 'living', 1, user_id),
    ('Bedroom', 'bedroom', 1, user_id),
    ('Kitchen', 'kitchen', 1, user_id);
    
    EXCEPTION
        WHEN others THEN
            user_id := NULL;
            message := 'Error creating user: ' || SQLERRM;
END;
$$;

-- Example usage:
-- CALL sp_create_user('new_user', 'new@example.com', 'password123', 'user', NULL, NULL);