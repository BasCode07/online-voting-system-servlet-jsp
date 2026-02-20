<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>Contesters Registry | Admin</title>
    <style>
        body { background-color: #f8f9fc; }
        .table-card { border: none; border-radius: 12px; overflow: hidden; }
        .table thead th { 
            background-color: #f8f9fc; 
            text-transform: uppercase; 
            font-size: 0.75rem; 
            letter-spacing: 1px; 
            color: #4e73df; 
            border-bottom: 2px solid #e3e6f0;
        }
        .status-badge { width: 100px; display: inline-block; text-align: center; }
        .reason-text { max-width: 250px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; cursor: help; }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">
<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-4">
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${root}/admin/dashboard" class="text-decoration-none">Admin Dashboard</a></li>
            <li class="breadcrumb-item active" aria-current="page">Contesters Registry</li>
        </ol>
    </nav>

    <div class="d-sm-flex align-items-center justify-content-between mb-4">
        <h3 class="fw-bold text-dark mb-0">Contesters Registry</h3>
        <div class="d-flex gap-2">
             <button class="btn btn-sm btn-outline-primary" onclick="window.print()">
                <i class="bi bi-printer me-1"></i> Print Report
             </button>
        </div>
    </div>

    <div class="card table-card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead>
                    <tr>
                        <th class="ps-4">Candidate Name</th>
                        <th>Position</th>
                        <th>Status</th>
                        <th>Application Details</th>
                        <th class="pe-4">Decision Note</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty allContesters}">
                            <c:forEach var="c" items="${allContesters}">
                                <tr>
                                    <td class="ps-4">
                                        <div class="fw-bold text-dark">${c.user.fullName}</div>
                                        
                                    </td>
                                    <td>
                                        <span class="text-primary fw-medium">${c.position}</span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${c.status == 'APPROVED'}">
                                                <span class="badge bg-success-subtle text-success border border-success status-badge rounded-pill">
                                                    <i class="bi bi-check-circle me-1"></i> Approved
                                                </span>
                                            </c:when>
                                            <c:when test="${c.status == 'PENDING'}">
                                                <span class="badge bg-warning-subtle text-warning border border-warning status-badge rounded-pill">
                                                    <i class="bi bi-clock me-1"></i> Pending
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger-subtle text-danger border border-danger status-badge rounded-pill">
                                                    <i class="bi bi-x-circle me-1"></i> Denied
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <span class="small text-muted d-inline-block text-truncate" style="max-width: 200px;" title="${c.reasonForPosition}">
                                            ${c.reasonForPosition}
                                        </span>
                                    </td>
                                    <td class="pe-4">
                                        <c:choose>
                                            <c:when test="${c.status == 'DENIED'}">
                                                <span class="text-danger small italic" title="${c.rejectionReason}">
                                                    <i class="bi bi-info-circle me-1"></i> ${c.rejectionReason}
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted small">---</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="5" class="text-center py-5 text-muted">
                                    No contesters found in the database.
                                </td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>
</body>
</html>