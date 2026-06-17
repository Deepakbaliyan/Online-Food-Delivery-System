<%@ page isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Oops! - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="auth-page">
    <div class="container text-center">
        <div style="font-size:8rem;color:var(--primary);opacity:0.3;"><i class="fas fa-exclamation-triangle"></i></div>
        <h1 style="font-weight:700;font-size:3rem;">Oops!</h1>
        <p style="color:var(--gray-600);font-size:1.2rem;">Something went wrong. The page you're looking for doesn't exist or an error occurred.</p>
        <div class="mt-4">
            <a href="index.jsp" class="btn btn-primary btn-lg"><i class="fas fa-home"></i> Go Home</a>
            <a href="javascript:history.back()" class="btn btn-outline btn-lg ms-2"><i class="fas fa-arrow-left"></i> Go Back</a>
        </div>
    </div>
</body>
</html>
