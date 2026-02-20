<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>User Profile | ${user.fullName}</title>
    <style>
        body { background-color: #f8f9fc; }
        .profile-card { border: none; border-radius: 15px; }
        .detail-label { font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.5px; color: #858796; font-weight: 700; }
        .detail-value { color: #4e73df; font-weight: 500; }
        .avatar-circle { 
            width: 80px; height: 80px; background: #eaecf4; color: #4e73df; 
            font-size: 2rem; border-radius: 50%; display: flex; 
            align-items: center; justify-content: center; margin-bottom: 1rem;
        }
        .action-zone { border-top: 1px solid #e3e6f0; padding-top: 1.5rem; margin-top: 1.5rem; }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-5">
    <nav aria-label="breadcrumb" class="mb-4">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${root}/admin/users" class="text-decoration-none text-muted"><i class="bi bi-arrow-left"></i> Back to Users</a></li>
            <li class="breadcrumb-item active">${user.fullName}</li>
        </ol>
    </nav>

    <div class="row justify-content-center">
        <div class="col-lg-10">
            <div class="card profile-card shadow-sm">
                <div class="card-body p-5">
                    
                    <div class="d-flex align-items-center mb-5">
                        <div class="avatar-circle shadow-sm me-4 mb-0">
                            ${user.fullName.substring(0,1)}
                        </div>
                        <div>
                            <h2 class="fw-bold text-dark mb-1">${user.fullName}</h2>
                            <p class="text-muted mb-0"><i class="bi bi-envelope me-2"></i>${user.email}</p>
                        </div>
                    </div>

                    <div class="row g-4">
                        <div class="col-md-6">
                            <div class="detail-label">Current Role</div>
                            <div class="mt-1">
                                <span class="badge ${user.role == 'ADMIN' ? 'bg-danger-subtle text-danger border border-danger' : 'bg-primary-subtle text-primary border border-primary'} rounded-pill px-3">
                                    ${user.role}
                                </span>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="detail-label">Account Status</div>
                            <div class="mt-1">
                                <span class="badge ${user.status == 'SUSPENDED' ? 'bg-warning-subtle text-warning' : 'bg-success-subtle text-success'} rounded-pill px-3">
                                    ${user.status}
                                </span>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="detail-label">Date of Birth</div>
                            <div class="detail-value mt-1 text-dark">${user.dateOfBirth}</div>
                        </div>
                        <div class="col-md-6">
                            <div class="detail-label">Email Verification</div>
                            <div class="mt-1">
                                <c:choose>
                                    <c:when test="${user.emailVerified}">
                                        <span class="text-success small fw-bold"><i class="bi bi-check-circle-fill me-1"></i> Verified</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-danger small fw-bold"><i class="bi bi-x-circle-fill me-1"></i> Unverified</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>

                    <div class="action-zone">
                        <h6 class="text-dark fw-bold mb-3">Administrative Controls</h6>
                        <div class="d-flex flex-wrap gap-2">
                            
                            <c:if test="${user.role != 'ADMIN'}">
                                <button class="btn btn-outline-success btn-sm rounded-pill px-4" data-bs-toggle="modal" data-bs-target="#promoteModal">
                                    <i class="bi bi-shield-plus me-1"></i> Promote
                                </button>
                            </c:if>

                            <c:if test="${user.role == 'ADMIN'}">
                                <button class="btn btn-outline-warning btn-sm rounded-pill px-4" data-bs-toggle="modal" data-bs-target="#demoteModal">
                                    <i class="bi bi-shield-minus me-1"></i> Demote
                                </button>
                            </c:if>

                            <c:choose>
                                <c:when test="${user.status == 'ACTIVE'}">
                                    <button class="btn btn-outline-secondary btn-sm rounded-pill px-4" data-bs-toggle="modal" data-bs-target="#suspendModal">
                                        <i class="bi bi-slash-circle me-1"></i> Suspend
                                    </button>
                                </c:when>
                                <c:otherwise>
                                     <form method="post" action="${root}/admin/user/suspend">
                                        <input type="hidden" name="id" value="${user.id}">
                                        <button class="btn btn-outline-success btn-sm rounded-pill px-4">Activate</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>

                            <button class="btn btn-outline-danger btn-sm rounded-pill px-4" data-bs-toggle="modal" data-bs-target="#deleteModal">
                                <i class="bi bi-trash me-1"></i> Delete
                            </button>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="promoteModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header border-0">
                <h5 class="modal-title fw-bold">Promote to Admin?</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-muted">
                This will give <strong>${user.fullName}</strong> full access to the administration panel.
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-light rounded-pill" data-bs-dismiss="modal">Cancel</button>
                <form method="post" action="${root}/admin/user/promote">
                    <input type="hidden" name="id" value="${user.id}">
                    <button type="submit" class="btn btn-success rounded-pill px-4">Confirm Promotion</button>
                </form>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="demoteModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header border-0">
                <h5 class="modal-title fw-bold">Demote to Voter?</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-muted">
                User will lose all administrative privileges.
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-light rounded-pill" data-bs-dismiss="modal">Cancel</button>
                <form method="post" action="${root}/admin/user/demote">
                    <input type="hidden" name="id" value="${user.id}">
                    <button type="submit" class="btn btn-warning rounded-pill px-4">Confirm Demotion</button>
                </form>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="suspendModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header border-0">
                <h5 class="modal-title fw-bold">Suspend Account?</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-muted">
                The user will be unable to log in or cast votes until reactivated.
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-light rounded-pill" data-bs-dismiss="modal">Cancel</button>
                <form method="post" action="${root}/admin/user/suspend">
                    <input type="hidden" name="id" value="${user.id}">
                    <button type="submit" class="btn btn-secondary rounded-pill px-4">Suspend User</button>
                </form>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="deleteModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header border-0">
                <h5 class="modal-title fw-bold text-danger">Permanent Deletion?</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p class="text-muted">Are you sure you want to delete <strong>${user.fullName}</strong>?</p>
                <div class="alert alert-danger py-2 small border-0">
                    <i class="bi bi-exclamation-triangle-fill me-1"></i> This action cannot be undone.
                </div>
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-light rounded-pill" data-bs-dismiss="modal">Cancel</button>
                <form method="post" action="${root}/admin/user/delete">
                    <input type="hidden" name="id" value="${user.id}">
                    <button type="submit" class="btn btn-danger rounded-pill px-4">Delete Permanently</button>
                </form>
            </div>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>
</body>
</html>
