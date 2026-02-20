<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>Verify Email | Voting System</title>
    <style>
        body { background-color: #f8f9fa; }
        .otp-card { border: none; border-radius: 16px; }
        .otp-icon {
            font-size: 3rem;
            color: #0d6efd;
            background: rgba(13, 110, 253, 0.1);
            width: 80px;
            height: 80px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            margin: 0 auto 20px;
        }
        .otp-input {
            letter-spacing: 12px;
            font-size: 2rem;
            font-weight: bold;
            text-align: center;
            border-radius: 12px;
            border: 2px solid #dee2e6;
        }
        .otp-input:focus {
            border-color: #0d6efd;
            box-shadow: none;
        }
        .resend-text { font-size: 0.9rem; }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-5 my-auto">
    <div class="row justify-content-center">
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

            <div class="card otp-card shadow-sm">
                <div class="card-body p-4 p-md-5 text-center">
                    <div class="otp-icon">
                        <i class="bi bi-envelope-check"></i>
                    </div>
                    
                    <h3 class="fw-bold">Verify Your Email</h3>
                    <p class="text-muted mb-4">
                        We've sent a 6-digit verification code to your email address. Please enter it below.
                    </p>

                    <form id="registrationForm" method="post" action="${root}/auth/verify">
                        <div class="mb-4">
                            <input type="text" 
                                   name="code" 
                                   id="otpInput"
                                   class="form-control otp-input" 
                                   placeholder="000000"
                                   maxlength="6"
                                   pattern="\d{6}" 
                                   inputmode="numeric"
                                   autocomplete="one-time-code"
                                   required 
                                   autofocus>
                            <div class="form-text mt-3">Enter the 6-digit code.</div>
                        </div>

                        <div class="d-grid gap-2">
                            <button type="submit" id="submitBtn" class="btn btn-primary btn-lg rounded-pill py-3 fw-bold" disabled>
                                <span id="btnText">Verify Account</span>
                                <span id="btnSpinner" class="spinner-border spinner-border-sm d-none" role="status"></span>
                            </button>
                        </div>
                    </form>

                    <div class="mt-4 resend-text">
                        <span class="text-muted">Didn't receive the code?</span><br>
                        <button id="resendBtn" class="btn btn-link text-decoration-none fw-bold p-0" disabled>
                            Resend Code <span id="timer">(30s)</span>
                        </button>
                    </div>
                </div>
            </div>

            <div class="text-center mt-4">
                <a href="${root}/auth/login" class="text-muted text-decoration-none small">
                    <i class="bi bi-arrow-left me-1"></i> Back to Login
                </a>
            </div>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>

</body>
</html>
