<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp"%>
    <title>Login | Voter Portal</title>
    <style>
        body { background-color: #f8f9fa; }
        .login-card { border: none; border-radius: 12px; }
        .form-label { font-weight: 600; color: #495057; }
        .btn-login { padding: 12px; font-weight: 600; }
    </style>
</head>
<body>
    <%@ include file="../fragment/navbar.jsp"%>

    <div class="container py-5">
        <div class="row justify-content-center align-items-center" style="min-height: 70vh;">
            <div class="col-12 col-md-8 col-lg-5">
                
                <c:if test="${not empty error}">
                    <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${error}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>
                  <c:if test="${not empty sessionScope.flash}">
                    <div class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>

                <div class="card login-card shadow-sm">
                    <div class="card-body p-4 p-md-5">
                        <div class="text-center mb-4">
                            <h2 class="fw-bold text-primary">Welcome Back</h2>
                            <p class="text-muted">Please enter your credentials to login</p>
                        </div>

                        <form id="loginForm" method="post" action="${root}/auth/login" class="needs-validation">
                            
                            <div class="mb-3">
                                <label class="form-label">Email Address</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-white text-muted"><i class="bi bi-envelope"></i></span>
                                    <input type="email" name="email" class="form-control" placeholder="name@example.com" required>
                                </div>
                            </div>

                            <div class="mb-4">
                                <div class="d-flex justify-content-between">
                                    <label class="form-label">Password</label>
                                    <a href="${root}/auth/forgot-password" class="small text-decoration-none">Forgot Password?</a>
                                </div>
                                <div class="input-group">
                                    <span class="input-group-text bg-white text-muted"><i class="bi bi-lock"></i></span>
                                    <input type="password" name="password" id="loginPassword" class="form-control" placeholder="Enter password" required>
                                    <button class="btn btn-outline-secondary toggle-password" type="button" data-target="loginPassword">
                                        <i class="bi bi-eye" id="passwordIcon"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" id="submitBtn" class="btn btn-primary btn-login" disabled>
                                    <span id="btnText">Sign In</span>
                                    <span id="btnSpinner" class="spinner-border spinner-border-sm d-none" role="status" aria-hidden="true"></span>
                                </button>
                            </div>

                            <div class="text-center mt-4">
                                <p class="text-muted small">New user? <a href="${root}/auth/register/voter" class="text-decoration-none fw-bold">Create an account</a></p>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <%@ include file="../fragment/footer.jsp"%>
</body>
</html>