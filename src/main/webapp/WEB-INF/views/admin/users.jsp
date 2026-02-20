<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>Manage Users | Admin</title>
    <style>
        body { background-color: #f8f9fc; }
        .table-card { border: none; border-radius: 12px; overflow: hidden; }
        .table thead th { background-color: #f8f9fc; text-transform: uppercase; font-size: 0.75rem; letter-spacing: 1px; color: #4e73df; border-bottom: none; }
        .user-avatar { width: 35px; height: 35px; background: #4e73df; color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: bold; font-size: 0.8rem; }
        .dropdown-toggle::after { display: none; } /* Hide default arrow for cleaner look */
    </style>
</head>
<body class="d-flex flex-column min-vh-100">
<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-4">
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${root}/admin/dashboard" class="text-decoration-none">Admin Dashboard</a></li>
            <li class="breadcrumb-item active" aria-current="page">User Management</li>
        </ol>
    </nav>
       <c:if test="${not empty sessionScope.flash}">
                    <div class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h3 class="fw-bold text-dark mb-0">Registered Users</h3>
        <span class="badge bg-primary rounded-pill">${users.size()} Total Users</span>
    </div>

    <div class="card table-card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead>
                    <tr>
                        <th class="ps-4">User</th>
                        <th>Email</th>
                        <th>DOB</th>
                        <th>status</th>
                        <th>Role</th>
                        <th>verified</th>
                        <th>isLogin</th>
                        <th class="text-end pe-4">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="u" items="${users}">
                        <tr>
                            <td class="ps-4">
                                <div class="d-flex align-items-center">
                                    <div class="user-avatar me-3">${u.fullName.substring(0,1)}</div>
                                    <div class="fw-bold text-dark">${u.fullName}</div>
                                </div>
                            </td>
                            <td class="text-muted">${u.email}</td>
                            <td class="text-muted">${u.dateOfBirth}</td>
                            <td>
                            <span class="badge ${u.status == 'SUSPENDED' ? 'bg-warning' : 'bg-info'}">
                            ${u.status}
                            </span>
                            </td>
                            <td>
                                <span class="badge ${u.role == 'ADMIN' ? 'bg-danger' : 'bg-info'} rounded-pill">
                                    ${u.role}
                                </span>
                            </td>
                            <td>
                            	<span class="badge ${u.emailVerified == 'true' ? 'bg-primary' : 'bg-danger'}">${u.emailVerified}</span>
                            </td>
                            <td>
                            	<span class="badge ${u.login == 'true' ? 'bg-info' : 'bg-warning'}">${u.login}</span>
                            </td>
                            <td class="text-end pe-4">
                           	<a href="${root}/admin/user/details?id=${u.id}" 
   class="btn btn-sm btn-outline-primary">
    View Details
</a>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<div class="modal fade" id="confirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header border-0 pb-0">
                <h5 class="modal-title fw-bold" id="modalTitle">Confirm Action</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body py-3">
                <p id="modalBodyText" class="text-muted mb-0"></p>
            </div>
            <div class="modal-footer border-0 pt-0">
                <button type="button" class="btn btn-light rounded-pill px-4" data-bs-dismiss="modal">Cancel</button>
                <button type="button" id="confirmBtn" class="btn btn-primary rounded-pill px-4">Continue</button>
            </div>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>
<script src="${root}/js/admin-actions.js"></script>
</body>
</html>