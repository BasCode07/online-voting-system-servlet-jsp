<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp"%>
    <title>Reset - Password | Voter Portal</title>
</head>
<body>
    <%@ include file="../fragment/navbar.jsp"%>
		
<div class="container mt-5">
    <div class="row justify-content-center">
    
    	  <c:if test="${not empty sessionScope.flash}">
                    <div class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>
    
        <div class="col-md-5">

            <div class="card shadow-sm">
                <div class="card-body p-4">

                    <h4 class="text-center mb-3">Reset Password</h4>

                    <form method="post"
                          action="${root}/auth/reset-password">

                        <input type="hidden" name="token" value="${token}" />

                        <div class="mb-3">
                            <label class="form-label">New Password</label>
                            <input type="password"
                                   name="password"
                                   class="form-control"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Confirm Password</label>
                            <input type="password"
                                   name="confirmPassword"
                                   class="form-control"
                                   required>
                        </div>

                        <button type="submit"
                                class="btn btn-success w-100">
                            Reset Password
                        </button>
                    </form>

                </div>
            </div>

        </div>
    </div>
</div>
	
    <%@ include file="../fragment/footer.jsp"%>
</body>
</html>