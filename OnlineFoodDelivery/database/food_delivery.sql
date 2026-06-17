CREATE DATABASE IF NOT EXISTS online_food_delivery;
USE online_food_delivery;

-- Users table (Admin, Restaurant, Customer, Delivery Agent)
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    role ENUM('admin', 'restaurant', 'customer', 'delivery') NOT NULL DEFAULT 'customer',
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Restaurants
CREATE TABLE restaurants (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    cuisine VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    pincode VARCHAR(10),
    image VARCHAR(500),
    rating DECIMAL(2,1) DEFAULT 0.0,
    delivery_fee DECIMAL(10,2) DEFAULT 0.00,
    min_order DECIMAL(10,2) DEFAULT 0.00,
    delivery_time VARCHAR(50) DEFAULT '30-40 min',
    is_available BOOLEAN DEFAULT TRUE,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    opening_time TIME DEFAULT '09:00:00',
    closing_time TIME DEFAULT '22:00:00',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Menu Categories
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

-- Menu Items
CREATE TABLE menu_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT NOT NULL,
    category_id INT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    discount_price DECIMAL(10,2),
    image VARCHAR(500),
    is_vegetarian BOOLEAN DEFAULT FALSE,
    is_available BOOLEAN DEFAULT TRUE,
    preparation_time INT DEFAULT 15,
    rating DECIMAL(2,1) DEFAULT 0.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- Orders
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_number VARCHAR(20) UNIQUE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    delivery_fee DECIMAL(10,2) DEFAULT 0.00,
    tax_amount DECIMAL(10,2) DEFAULT 0.00,
    final_amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending','confirmed','preparing','ready','out_for_delivery','delivered','cancelled') DEFAULT 'pending',
    payment_method ENUM('cod', 'card', 'wallet', 'upi') DEFAULT 'cod',
    payment_status ENUM('pending', 'paid', 'failed', 'refunded') DEFAULT 'pending',
    delivery_address TEXT NOT NULL,
    delivery_instructions TEXT,
    estimated_delivery_time DATETIME,
    ordered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
);

-- Order Items
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    menu_item_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    special_instructions TEXT,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)
);

-- Cart
CREATE TABLE cart (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    menu_item_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (menu_item_id) REFERENCES menu_items(id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
);

-- Delivery Management
CREATE TABLE deliveries (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL UNIQUE,
    delivery_agent_id INT,
    pickup_time DATETIME,
    delivered_time DATETIME,
    status ENUM('assigned','picked_up','in_transit','delivered','failed') DEFAULT 'assigned',
    delivery_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (delivery_agent_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Payments
CREATE TABLE payments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    transaction_id VARCHAR(100),
    status ENUM('pending', 'success', 'failed') DEFAULT 'pending',
    paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Reviews & Ratings
CREATE TABLE reviews (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    restaurant_id INT,
    menu_item_id INT,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE,
    FOREIGN KEY (menu_item_id) REFERENCES menu_items(id) ON DELETE CASCADE
);

-- Notifications
CREATE TABLE notifications (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('order','promo','system','delivery') DEFAULT 'system',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Sample Data

-- Admin
INSERT INTO users (name, email, password, phone, role, status) VALUES
('System Admin', 'admin@foodie.com', 'admin123', '9876543210', 'admin', 'active');

-- Restaurants (Users)
INSERT INTO users (name, email, password, phone, role, status) VALUES
('Punjab Grill', 'punjab@foodie.com', 'pass123', '9876543211', 'restaurant', 'active'),
('China Town', 'china@foodie.com', 'pass123', '9876543212', 'restaurant', 'active'),
('Pizza Paradise', 'pizza@foodie.com', 'pass123', '9876543213', 'restaurant', 'active'),
('Burger King', 'burger@foodie.com', 'pass123', '9876543214', 'restaurant', 'active'),
('Dosa Express', 'dosa@foodie.com', 'pass123', '9876543215', 'restaurant', 'active'),
('Sushi Master', 'sushi@foodie.com', 'pass123', '9876543216', 'restaurant', 'active'),
('Taco Bell', 'taco@foodie.com', 'pass123', '9876543217', 'restaurant', 'active'),
('Biryani House', 'biryani@foodie.com', 'pass123', '9876543218', 'restaurant', 'active'),
('Sweet Tooth', 'sweet@foodie.com', 'pass123', '9876543219', 'restaurant', 'active'),
('Healthy Bites', 'healthy@foodie.com', 'pass123', '9876543220', 'restaurant', 'active');

-- Customers
INSERT INTO users (name, email, password, phone, address, role, status) VALUES
('Rahul Sharma', 'rahul@email.com', 'user123', '9988776655', '12, MG Road, Bangalore', 'customer', 'active'),
('Priya Patel', 'priya@email.com', 'user123', '9988776656', '45, Jubilee Hills, Hyderabad', 'customer', 'active'),
('Amit Singh', 'amit@email.com', 'user123', '9988776657', '78, Indiranagar, Bangalore', 'customer', 'active'),
('Sneha Reddy', 'sneha@email.com', 'user123', '9988776658', '23, Koramangala, Bangalore', 'customer', 'active'),
('Vikram Joshi', 'vikram@email.com', 'user123', '9988776659', '56, Whitefield, Bangalore', 'customer', 'active');

-- Delivery Agents
INSERT INTO users (name, email, password, phone, role, status) VALUES
('Rajesh Kumar', 'rajesh.d@foodie.com', 'del123', '8877665544', 'delivery', 'active'),
('Suresh Reddy', 'suresh.d@foodie.com', 'del123', '8877665545', 'delivery', 'active'),
('Deepa Nair', 'deepa.d@foodie.com', 'del123', '8877665546', 'delivery', 'active'),
('Manoj Tiwari', 'manoj.d@foodie.com', 'del123', '8877665547', 'delivery', 'active');

-- Restaurants Details
INSERT INTO restaurants (user_id, name, description, cuisine, phone, address, city, state, pincode, image, rating, delivery_fee, min_order, delivery_time, status) VALUES
(2, 'Punjab Grill', 'Authentic North Indian cuisine with rich flavors and traditional recipes', 'North Indian', '9876543211', '15, MG Road, Bangalore', 'Bangalore', 'Karnataka', '560001', '/images/restaurant-1.jpg', 4.5, 40.00, 150.00, '25-35 min', 'approved'),
(3, 'China Town', 'Delicious Chinese dishes prepared by expert chefs from Sichuan province', 'Chinese', '9876543212', '42, Brigade Road, Bangalore', 'Bangalore', 'Karnataka', '560002', '/images/restaurant-2.jpg', 4.3, 35.00, 200.00, '30-40 min', 'approved'),
(4, 'Pizza Paradise', 'Wood-fired pizzas with fresh ingredients and Italian herbs', 'Italian', '9876543213', '88, Church Street, Bangalore', 'Bangalore', 'Karnataka', '560003', '/images/restaurant-3.jpg', 4.4, 50.00, 250.00, '20-30 min', 'approved'),
(5, 'Burger King', 'Juicy burgers loaded with flavors, served with crispy fries', 'Fast Food', '9876543214', '56, Commercial Street, Bangalore', 'Bangalore', 'Karnataka', '560004', '/images/restaurant-4.jpg', 4.2, 30.00, 100.00, '15-25 min', 'approved'),
(6, 'Dosa Express', 'Crispy dosas and authentic South Indian tiffin items', 'South Indian', '9876543215', '34, Jayanagar, Bangalore', 'Bangalore', 'Karnataka', '560005', '/images/restaurant-5.jpg', 4.6, 25.00, 80.00, '20-30 min', 'approved'),
(7, 'Sushi Master', 'Premium Japanese sushi and sashimi made fresh daily', 'Japanese', '9876543216', '67, Koramangala, Bangalore', 'Bangalore', 'Karnataka', '560006', '/images/restaurant-6.jpg', 4.1, 60.00, 300.00, '35-45 min', 'approved'),
(8, 'Taco Bell', 'Mexican-style tacos, burritos, and nachos with spicy salsas', 'Mexican', '9876543217', '22, Indiranagar, Bangalore', 'Bangalore', 'Karnataka', '560007', '/images/restaurant-7.jpg', 4.0, 30.00, 120.00, '20-30 min', 'approved'),
(9, 'Biryani House', 'Fragrant biryanis cooked with aromatic spices and tender meat', 'Mughlai', '9876543218', '90, Shivajinagar, Bangalore', 'Bangalore', 'Karnataka', '560008', '/images/restaurant-8.jpg', 4.7, 45.00, 200.00, '30-40 min', 'approved'),
(10, 'Sweet Tooth', 'Heavenly desserts, cakes, pastries, and ice creams', 'Desserts', '9876543219', '12, Malleswaram, Bangalore', 'Bangalore', 'Karnataka', '560009', '/images/restaurant-9.jpg', 4.3, 20.00, 50.00, '15-20 min', 'approved'),
(11, 'Healthy Bites', 'Nutritious salads, smoothie bowls, and organic meals', 'Healthy', '9876543220', '78, HSR Layout, Bangalore', 'Bangalore', 'Karnataka', '560010', '/images/restaurant-10.jpg', 4.4, 35.00, 150.00, '20-30 min', 'approved');

-- Categories for Punjab Grill (restaurant_id=1)
INSERT INTO categories (restaurant_id, name, description) VALUES
(1, 'Starters', 'Appetizing starters and appetizers'),
(1, 'Main Course', 'Hearty main course dishes'),
(1, 'Breads', 'Freshly baked Indian breads'),
(1, 'Desserts', 'Traditional Indian desserts');

-- Categories for China Town (restaurant_id=2)
INSERT INTO categories (restaurant_id, name, description) VALUES
(2, 'Soups', 'Hot and sour soups'),
(2, 'Noodles', 'Hand-pulled noodles'),
(2, 'Rice', 'Fried rice specialties'),
(2, 'Desserts', 'Chinese desserts');

-- Menu Items - Punjab Grill
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, is_vegetarian, preparation_time, rating) VALUES
(1, 1, 'Paneer Tikka', 'Grilled cottage cheese with spices', 299.00, 249.00, TRUE, 20, 4.5),
(1, 1, 'Chicken Tikka', 'Tandoori chicken pieces', 349.00, NULL, FALSE, 25, 4.3),
(1, 1, 'Veg Samosa', 'Crispy fried samosas', 149.00, 99.00, TRUE, 15, 4.2),
(1, 2, 'Butter Chicken', 'Creamy tomato-based chicken curry', 399.00, 349.00, FALSE, 30, 4.7),
(1, 2, 'Dal Makhani', 'Slow-cooked black lentils', 249.00, NULL, TRUE, 25, 4.4),
(1, 2, 'Palak Paneer', 'Spinach with cottage cheese', 279.00, NULL, TRUE, 20, 4.3),
(1, 2, 'Chicken Curry', 'Traditional spicy chicken curry', 349.00, 299.00, FALSE, 25, 4.1),
(1, 3, 'Garlic Naan', 'Tandoor-baked garlic bread', 49.00, NULL, TRUE, 10, 4.5),
(1, 3, 'Butter Naan', 'Soft butter naan', 39.00, NULL, TRUE, 10, 4.4),
(1, 3, 'Tandoori Roti', 'Whole wheat bread', 29.00, NULL, TRUE, 8, 4.2),
(1, 4, 'Gulab Jamun', 'Deep-fried milk dumplings in syrup', 99.00, 79.00, TRUE, 10, 4.6),
(1, 4, 'Kheer', 'Rice pudding with nuts', 129.00, NULL, TRUE, 5, 4.3);

-- Menu Items - China Town
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, is_vegetarian, preparation_time, rating) VALUES
(2, 5, 'Manchow Soup', 'Hot and spicy vegetable soup', 179.00, 149.00, TRUE, 15, 4.2),
(2, 5, 'Hot & Sour Soup', 'Spicy and tangy chicken soup', 199.00, NULL, FALSE, 15, 4.1),
(2, 6, 'Hakka Noodles', 'Stir-fried noodles with vegetables', 249.00, 199.00, TRUE, 20, 4.3),
(2, 6, 'Chicken Noodles', 'Noodles with shredded chicken', 299.00, NULL, FALSE, 20, 4.4),
(2, 6, 'Schezwan Noodles', 'Spicy schezwan style noodles', 269.00, NULL, FALSE, 20, 4.2),
(2, 7, 'Fried Rice', 'Classic vegetable fried rice', 229.00, 199.00, TRUE, 15, 4.1),
(2, 7, 'Chicken Fried Rice', 'Rice with tender chicken pieces', 279.00, NULL, FALSE, 20, 4.3),
(2, 7, 'Shrimp Fried Rice', 'Rice with succulent shrimp', 349.00, NULL, FALSE, 25, 4.2),
(2, 8, 'Fortune Cookies', 'Crispy fortune cookies', 49.00, NULL, TRUE, 5, 3.8),
(2, 8, 'Ice Cream', 'Vanilla or chocolate scoop', 99.00, NULL, TRUE, 5, 4.0);

-- Menu Items - Pizza Paradise
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, preparation_time, rating) VALUES
(3, NULL, 'Margherita Pizza', 'Classic cheese and tomato pizza', 299.00, 249.00, 20, 4.5),
(3, NULL, 'Pepperoni Pizza', 'Pepperoni with mozzarella cheese', 399.00, 349.00, 25, 4.4),
(3, NULL, 'BBQ Chicken Pizza', 'Grilled chicken with BBQ sauce', 449.00, NULL, 25, 4.3),
(3, NULL, 'Farmhouse Pizza', 'Fresh vegetables and herbs', 349.00, 299.00, 20, 4.2),
(3, NULL, 'Garlic Bread', 'Toasted bread with garlic butter', 149.00, 99.00, 10, 4.1),
(3, NULL, 'Pasta Alfredo', 'Creamy white sauce pasta', 279.00, NULL, 15, 4.2),
(3, NULL, 'Tiramisu', 'Italian coffee dessert', 199.00, NULL, 5, 4.5);

-- Menu Items - Burger King
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, preparation_time, rating) VALUES
(4, NULL, 'Whopper Burger', 'Flame-grilled beef burger', 249.00, 199.00, 15, 4.4),
(4, NULL, 'Chicken Crispy', 'Crispy chicken burger', 199.00, 149.00, 12, 4.2),
(4, NULL, 'Veggie Burger', 'Plant-based patty burger', 179.00, NULL, 12, 4.1),
(4, NULL, 'French Fries', 'Crispy golden fries', 99.00, 79.00, 8, 4.3),
(4, NULL, 'Chicken Nuggets', 'Crispy chicken nuggets (6 pcs)', 149.00, NULL, 10, 4.0),
(4, NULL, 'Milkshake', 'Thick creamy milkshake', 149.00, 129.00, 8, 4.5);

-- Menu Items - Dosa Express
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, is_vegetarian, preparation_time, rating) VALUES
(5, NULL, 'Masala Dosa', 'Crispy dosa with potato filling', 149.00, 119.00, TRUE, 15, 4.6),
(5, NULL, 'Plain Dosa', 'Classic crispy dosa', 99.00, 79.00, TRUE, 12, 4.3),
(5, NULL, 'Rava Dosa', 'Semolina crispy dosa', 129.00, NULL, TRUE, 15, 4.4),
(5, NULL, 'Idli Sambar', 'Steamed rice cakes with sambar', 89.00, 69.00, TRUE, 10, 4.5),
(5, NULL, 'Vada', 'Crispy fried lentil donuts', 59.00, NULL, TRUE, 8, 4.2),
(5, NULL, 'Uttapam', 'Thick rice pancake with toppings', 119.00, NULL, TRUE, 12, 4.1),
(5, NULL, 'Filter Coffee', 'Traditional South Indian coffee', 49.00, NULL, TRUE, 5, 4.7);

-- Menu Items - Biryani House
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, preparation_time, rating) VALUES
(8, NULL, 'Chicken Biryani', 'Fragrant basmati with tender chicken', 299.00, 249.00, 30, 4.7),
(8, NULL, 'Mutton Biryani', 'Rich mutton biryani with spices', 399.00, 349.00, 35, 4.6),
(8, NULL, 'Veg Biryani', 'Fresh vegetable biryani', 249.00, 199.00, 25, 4.3),
(8, NULL, 'Hyderabadi Dum Biryani', 'Special dum-style biryani', 349.00, NULL, 40, 4.8),
(8, NULL, 'Raita', 'Cooling yogurt side', 49.00, NULL, 5, 4.2),
(8, NULL, 'Salad', 'Fresh cucumber-onion salad', 39.00, NULL, 5, 4.0);

-- Menu Items - Sweet Tooth
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, is_vegetarian, preparation_time, rating) VALUES
(9, NULL, 'Chocolate Cake', 'Rich moist chocolate cake slice', 199.00, 149.00, TRUE, 10, 4.6),
(9, NULL, 'Red Velvet Cupcake', 'Cream cheese frosted cupcake', 129.00, 99.00, TRUE, 8, 4.4),
(9, NULL, 'Ice Cream Sundae', 'Triple scoop with toppings', 249.00, NULL, TRUE, 5, 4.5),
(9, NULL, 'Brownie', 'Fudgy chocolate brownie', 149.00, 119.00, TRUE, 10, 4.3),
(9, NULL, 'Fruit Tart', 'Fresh fruit pastry tart', 179.00, NULL, TRUE, 12, 4.2),
(9, NULL, 'Cheesecake', 'New York style cheesecake', 249.00, NULL, TRUE, 5, 4.6),
(9, NULL, 'Macarons (6 pcs)', 'French macaron assortment', 299.00, NULL, TRUE, 10, 4.1);

-- Menu Items - Healthy Bites
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, is_vegetarian, preparation_time, rating) VALUES
(10, NULL, 'Green Salad', 'Fresh garden salad with dressing', 199.00, 149.00, TRUE, 8, 4.3),
(10, NULL, 'Quinoa Bowl', 'Superfood quinoa with vegetables', 299.00, NULL, TRUE, 15, 4.4),
(10, NULL, 'Smoothie Bowl', 'Acai smoothie with granola', 249.00, 199.00, TRUE, 10, 4.5),
(10, NULL, 'Grilled Chicken Salad', 'Protein-packed chicken salad', 349.00, NULL, FALSE, 15, 4.2),
(10, NULL, 'Avocado Toast', 'Whole grain toast with avocado', 229.00, NULL, TRUE, 8, 4.3),
(10, NULL, 'Fresh Juice', 'Cold-pressed seasonal juice', 149.00, 119.00, TRUE, 5, 4.1),
(10, NULL, 'Protein Shake', 'Plant-based protein shake', 199.00, NULL, TRUE, 5, 4.0);

-- Menu Items - Taco Bell
INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, preparation_time, rating) VALUES
(7, NULL, 'Crunchy Taco', 'Crispy corn taco with fillings', 149.00, 119.00, 10, 4.1),
(7, NULL, 'Burrito Supreme', 'Large flour tortilla wrap', 249.00, 199.00, 15, 4.2),
(7, NULL, 'Nachos Supreme', 'Crispy nachos with cheese sauce', 199.00, NULL, 10, 4.0),
(7, NULL, 'Quesadilla', 'Grilled cheese tortilla', 179.00, NULL, 12, 4.1),
(7, NULL, 'Taco Salad', 'Fresh salad in taco bowl', 229.00, NULL, 12, 3.9),
(7, NULL, 'Churros', 'Cinnamon sugar fried dough', 129.00, 99.00, 8, 4.3);

-- Orders Sample
INSERT INTO orders (user_id, restaurant_id, order_number, total_amount, delivery_fee, tax_amount, final_amount, status, payment_method, payment_status, delivery_address, ordered_at) VALUES
(12, 1, 'ORD-20240001', 698.00, 40.00, 69.80, 807.80, 'delivered', 'cod', 'paid', '12, MG Road, Bangalore', '2024-01-15 12:30:00'),
(13, 2, 'ORD-20240002', 548.00, 35.00, 54.80, 637.80, 'delivered', 'upi', 'paid', '45, Jubilee Hills, Hyderabad', '2024-01-16 19:00:00'),
(14, 4, 'ORD-20240003', 348.00, 30.00, 34.80, 412.80, 'preparing', 'card', 'paid', '78, Indiranagar, Bangalore', '2024-01-17 13:00:00');

-- Order Items
INSERT INTO order_items (order_id, menu_item_id, quantity, price, subtotal) VALUES
(1, 6, 2, 349.00, 698.00),
(2, 16, 2, 249.00, 498.00),
(2, 20, 1, 49.00, 49.00),
(3, 28, 1, 249.00, 249.00),
(3, 30, 1, 99.00, 99.00);

-- Deliveries
INSERT INTO deliveries (order_id, delivery_agent_id, pickup_time, delivered_time, status) VALUES
(1, 17, '2024-01-15 13:00:00', '2024-01-15 13:45:00', 'delivered');

-- Reviews
INSERT INTO reviews (user_id, restaurant_id, rating, review) VALUES
(12, 1, 5, 'Amazing butter chicken! Best in town.'),
(13, 2, 4, 'Great noodles, authentic taste!'),
(14, 4, 4, 'Awesome burgers, quick delivery.');

-- Notifications
INSERT INTO notifications (user_id, title, message, type, is_read) VALUES
(12, 'Order Delivered', 'Your order ORD-20240001 has been delivered successfully!', 'order', FALSE),
(13, 'Order Delivered', 'Your order ORD-20240002 has been delivered successfully!', 'order', FALSE),
(14, 'Order Update', 'Your order ORD-20240003 is now being prepared.', 'order', FALSE);

-- Cart sample
INSERT INTO cart (user_id, menu_item_id, restaurant_id, quantity, price) VALUES
(14, 5, 2, 2, 269.00),
(14, 18, 2, 1, 279.00);
