<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp"%>
    <title>Forgot - Password | Voter Portal</title>
</head>
<body>
    <%@ include file="../fragment/navbar.jsp"%>	
<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-5">

            <div class="card shadow-sm">
                <div class="card-body p-4">

                    <h4 class="text-center mb-3">
                        Forgot Password
                    </h4>
                    <form method="post"
                          action="${root}/auth/forgot-password">

                        <div class="mb-3">
                            <label class="form-label">
                                Enter your registered email
                            </label>
                            <input type="email"
                                   name="email"
                                   class="form-control"
                                   required>
                        </div>

                        <button type="submit"
                                class="btn btn-primary w-100">
                            Send Reset Link
                        </button>
                    </form>

                    <div class="text-center mt-3">
                        <a href="${root}/auth/login">
                            Back to Login
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
    <%@ include file="../fragment/footer.jsp"%>
</body>
</html>