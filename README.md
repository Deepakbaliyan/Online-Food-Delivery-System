 FoodieExpress - Online Food Delivery System

A comprehensive Java-based online food delivery platform that connects customers with restaurants and delivery agents.

## Overview

FoodieExpress is a full-featured online food delivery system that provides a complete solution for restaurants to manage their online ordering and delivery operations. The platform supports multiple user roles including customers, restaurant owners, delivery agents, and administrators.

## Key Features

### For Customers
- Browse and search restaurants
- View restaurant menus and ratings
- Place orders with customizable items
- Manage cart and checkout
- Track order status
- Rate and review restaurants
- Receive order notifications

### For Restaurants
- Manage restaurant profile and menu
- Add and update menu items
- View and manage orders
- Track order status
- Manage ratings and reviews
- Set delivery fees and timing

### For Delivery Agents
- View assigned orders
- Update delivery status
- Track delivery locations
- Receive delivery notifications

### For Administrators
- Manage users (customers, restaurants, delivery agents)
- Approve/reject restaurant registrations
- Monitor system activity
- Manage delivery agents
- View system analytics

## Technology Stack

- **Backend**: Java EE (Servlets, JSP, JDBC)
- **Database**: MySQL
- **Web Interface**: JSP/HTML/CSS/JavaScript
- **Build Tool**: Maven
- **IDE**: Eclipse (based on .project file)

## Project Structure

```
OnlineFoodDelivery/
├── database/
│   └── food_delivery.sql          # Database schema and sample data
├── src/
│   └── main/
│       ├── java/
│       │   └── com/food/           # Java source code
│       │       ├── dao/           # Data Access Objects
│       │       ├── model/         # Model classes
│       │       ├── servlet/       # Servlets
│       │       └── util/          # Utility classes
│       └── webapp/                # Web application
│           ├── admin/             # Admin dashboard
│           ├── css/              # CSS stylesheets
│           ├── delivery/         # Delivery agent interface
│           ├── images/           # Images
│           ├── includes/         # Common JSP includes
│           ├── js/               # JavaScript files
│           ├── restaurant/       # Restaurant interface
│           ├── user/             # Customer interface
│           └── WEB-INF/          # Web application internals
└── Tomcat9/                       # Apache Tomcat server
```

## Database Setup

### Prerequisites
- MySQL server installed
- MySQL user with sufficient privileges

### Setup Instructions

1. Create the database:
   ```sql
   CREATE DATABASE IF NOT EXISTS online_food_delivery;
   ```

2. Import the schema:
   ```bash
   mysql -u your_username -p online_food_delivery < OnlineFoodDelivery/database/food_delivery.sql
   ```

3. Update database connection details in `WEB-INF/web.xml`:
   ```xml
   <resource-ref>
       <description>MySQL Database Connection</description>
       <res-ref-name>jdbc/foodie</res-ref-name>
       <res-type>javax.sql.DataSource</res-type>
       <res-auth>Container</res-auth>
   </resource-ref>
   ```

## Running the Application

### Prerequisites
- Java Development Kit (JDK) 8 or higher
- Apache Tomcat 9 or higher
- Maven (optional, for building)

### Steps to Run

1. **Deploy to Tomcat**:
   - Copy the `OnlineFoodDelivery` directory to `Tomcat9/webapps/`
   - Start Tomcat server

2. **Access the Application**:
   - Open your browser and navigate to: `http://localhost:8080/`
   - Default login credentials:
     - Admin: `admin@foodie.com` / `admin123`
     - Restaurant: `punjab@foodie.com` / `pass123`
     - Customer: `rahul@email.com` / `user123`
     - Delivery: `rajesh.d@foodie.com` / `del123`

## Database Schema

The application uses a MySQL database with the following main tables:

- **users**: User accounts (admin, restaurant, customer, delivery)
- **restaurants**: Restaurant information and details
- **categories**: Menu categories for restaurants
- **menu_items**: Restaurant menu items
- **orders**: Customer orders
- **order_items**: Items within orders
- **cart**: Shopping cart items
- **deliveries**: Delivery management
- **payments**: Payment records
- **reviews**: Customer reviews and ratings
- **notifications**: System notifications

## Key Java Classes

### Data Access Objects (DAO)
- `UserDAO.java`: User management
- `RestaurantDAO.java`: Restaurant management
- `MenuDAO.java`: Menu item management
- `OrderDAO.java`: Order management
- `CartDAO.java`: Cart management
- `DeliveryDAO.java`: Delivery management

### Model Classes
- `User.java`: User entity
- `Restaurant.java`: Restaurant entity
- `MenuItem.java`: Menu item entity
- `Order.java`: Order entity
- `CartItem.java`: Cart item entity
- `Delivery.java`: Delivery entity

### Servlets
- `AuthServlet.java`: User authentication
- `AdminServlet.java`: Admin operations
- `RestaurantServlet.java`: Restaurant operations
- `UserServlet.java`: Customer operations
- `OrderServlet.java`: Order management
- `CartServlet.java`: Cart operations
- `DeliveryServlet.java`: Delivery management

## Sample Data

The database includes sample data for:
- 1 Administrator
- 10 Restaurants (Punjab Grill, China Town, Pizza Paradise, etc.)
- 5 Customers
- 4 Delivery Agents
- Sample menu items, orders, and reviews

## Project Configuration

### Eclipse Project
- `.project`: Eclipse project configuration
- `.classpath`: Eclipse classpath
- `.settings/`: Eclipse settings directory

### Build Configuration
- `build/`: Build artifacts directory

### Server Configuration
- `Tomcat9/`: Apache Tomcat server installation

## How to Contribute

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test your changes
5. Submit a pull request


