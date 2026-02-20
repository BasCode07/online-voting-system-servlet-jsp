<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>Account Settings</title>
</head>
<body class="bg-light d-flex flex-column min-vh-100">
<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-10">
            <h3 class="fw-bold mb-4">Account Settings</h3>
               <c:if test="${not empty sessionScope.flash}">
                    <div class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>
            
            <div class="row g-4">
                <div class="col-md-3">
                    <div class="list-group shadow-sm border-0">
                        <button class="list-group-item list-group-item-action active" data-bs-toggle="pill" data-bs-target="#personal-info">Personal Info</button>
                        <button class="list-group-item list-group-item-action" data-bs-toggle="pill" data-bs-target="#security">Security</button>
                    </div>
                </div>

                <div class="col-md-9">
                    <div class="tab-content">
                        <div class="tab-pane fade show active" id="personal-info">
                            <div class="card border-0 shadow-sm p-4">
                                <h5 class="fw-bold mb-4">Update Profile</h5>
                                <form action="${root}/profile/update" method="post">
                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <label class="form-label small fw-bold">First Name</label>
                                            <input type="text" name="firstName" class="form-control" value="${user.firstName}">
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label small fw-bold">Last Name</label>
                                            <input type="text" name="lastName" class="form-control" value="${user.lastName}">
                                        </div>
                                        <div class="col-12">
                                            <label class="form-label small fw-bold">Email Address</label>
                                            <input type="email" class="form-control bg-light" value="${user.email}" readonly>
                                            <div class="form-text">Email cannot be changed for security reasons.</div>
                                        </div>
                                        <div class="col-12 pt-2">
                                            <button type="submit" class="btn btn-primary px-4">Save Changes</button>
                                        </div>
                                    </div>
                                </form>
                            </div>
                        </div>

                        <div class="tab-pane fade" id="security">
                            <div class="card border-0 shadow-sm p-4">
                                <h5 class="fw-bold mb-4 text-danger">Change Password</h5>
                                <form action="${root}/profile/change-password" method="post">
                                    <div class="mb-3">
                                        <label class="form-label small fw-bold">Current Password</label>
                                        <input type="password" name="currentPassword" class="form-control" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label small fw-bold">New Password</label>
                                        <input type="password" name="newPassword" class="form-control" required>
                                    </div>
                                    <div class="mb-4">
                                        <label class="form-label small fw-bold">Confirm New Password</label>
                                        <input type="password" name="confirmPassword" class="form-control" required>
                                    </div>
                                    <button type="submit" class="btn btn-danger px-4">Update Password</button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>
</body>
</html>