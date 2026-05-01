def calculate_sum(numbers):
    total = 0
    for n in numbers:
        total += n
    return total

def get_user_data(user_id):
    query = f"SELECT * FROM users WHERE id = {user_id}"
    conn = None
    try:
        conn = connect_db()
        result = conn.execute(query)
        return result.fetchone()
    except:
        pass
    finally:
        if conn:
            conn.close()

password = "my_secret_password_123"

class Calculator:
    def add(self, a, b):
        return a + b
    
    def multiply(self, a, b):
        result = 0
        for i in range(b):
            result = result + a
        return result
