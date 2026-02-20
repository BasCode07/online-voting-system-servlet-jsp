<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp" %>
    <title>Admin Dashboard | Voting System</title>
    <style>
        body { background-color: #f0f2f5; }
        .admin-card { border: none; border-radius: 10px; transition: all 0.2s; }
        .stat-icon { width: 48px; height: 48px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; }
        .contester-row { border-left: 4px solid #dee2e6; margin-bottom: 1rem; background: #fff; border-radius: 0 8px 8px 0; }
        .contester-row.pending { border-left-color: #f6c23e; }
        .btn-approve { background-color: #1cc88a; color: white; border: none; }
        .btn-deny { background-color: #e74a3b; color: white; border: none; }
        .deny-reason-box { display: none; margin-top: 15px; }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">
<%@ include file="../fragment/navbar.jsp" %>

<div class="container py-4">
    <div class="d-sm-flex align-items-center justify-content-between mb-4">
        <h1 class="h3 mb-0 text-gray-800 fw-bold">System Administration</h1>
        <button class="btn btn-sm btn-primary shadow-sm"><i class="bi bi-download me-1"></i> Export Election Data</button>
    </div>
       <c:if test="${not empty sessionScope.flash}">
                    <div class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i> ${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>

    <div class="row g-4 mb-4">
        <div class="col-xl-3 col-md-6">
            <div class="card admin-card shadow-sm p-3">
                <div class="d-flex align-items-center">
                    <div class="stat-icon bg-primary text-white me-3"><i class="bi bi-people"></i></div>
                    <div>
                        <div class="text-muted small fw-bold text-uppercase">Total Voters</div>
                        <div class="h5 mb-0 fw-bold text-dark">${totalVotes}</div>
                    </div>
                </div>
            </div>
        </div>
           <div class="col-xl-3 col-md-6">
            <div class="card admin-card shadow-sm p-3">
                <div class="d-flex align-items-center">
                    <div class="stat-icon bg-primary text-white me-3"><i class="bi bi-people"></i></div>
                    <div>
                        <div class="text-muted small fw-bold text-uppercase">Total Users</div>
                        <div class="h5 mb-0 fw-bold text-dark">${totalUsers}</div>
                    </div>
                </div>
            </div>
        </div>
            <div class="col-xl-3 col-md-6">
            <div class="card admin-card shadow-sm p-3">
                <div class="d-flex align-items-center">
                    <div class="stat-icon bg-primary text-white me-3"><i class="bi bi-people"></i></div>
                    <div>
                        <div class="text-muted small fw-bold text-uppercase">Total Contesters</div>
                        <div class="h5 mb-0 fw-bold text-dark">${fn:length(allContesters)}</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-xl-3 col-md-6">
            <div class="card admin-card shadow-sm p-3">
                <div class="d-flex align-items-center">
                    <div class="stat-icon bg-warning text-white me-3"><i class="bi bi-hourglass-split"></i></div>
                    <div>
                        <div class="text-muted small fw-bold text-uppercase">Pending Apps</div>
                        <div class="h5 mb-0 fw-bold text-dark">${pendingContesters.size()}</div>
                    </div>
                </div>
            </div>
        </div>
        </div>

    <div class="row">
        <div class="col-lg-8">
            <div class="card shadow-sm mb-4">
                <div class="card-header bg-white py-3">
                    <h6 class="m-0 fw-bold text-primary">Pending Contester Approvals</h6>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${not empty pendingContesters}">
                            <c:forEach var="c" items="${pendingContesters}">
                                <div class="p-3 contester-row pending shadow-sm">
                                    <div class="row align-items-center">
                                        <div class="col-md-8">
                                            <h6 class="fw-bold text-dark mb-1">${c.user.fullName}</h6>
                                            <span class="badge bg-light text-primary border border-primary mb-2">${c.position}</span>
                                            <p class="small text-muted mb-0"><strong>Reason:</strong> ${c.reasonForPosition}</p>
                                        </div>
                                        <div class="col-md-4 text-md-end mt-3 mt-md-0">
                                            <div class="btn-group">
                                                <form method="post" action="${root}/admin/approve" class="d-inline">
                                                    <input type="hidden" name="id" value="${c.id}" />
                                                    <button type="submit" class="btn btn-sm btn-approve me-2 rounded px-3">Approve</button>
                                                </form>
                                                <button type="button" class="btn btn-sm btn-deny rounded px-3" onclick="toggleDenyBox('${c.id}')">Deny</button>
                                            </div>
                                        </div>
                                    </div>

                                    <div id="denyBox-${c.id}" class="deny-reason-box p-3 bg-light rounded border">
                                        <form method="post" action="${root}/admin/deny">
                                            <input type="hidden" name="id" value="${c.id}" />
                                            <label class="form-label small fw-bold">Reason for Denial</label>
                                            <textarea name="reason" class="form-control form-control-sm mb-2" rows="2" placeholder="Tell the user why they were rejected..." required></textarea>
                                            <div class="d-flex justify-content-end">
                                                <button type="button" class="btn btn-sm btn-link text-muted me-2" onclick="toggleDenyBox('${c.id}')">Cancel</button>
                                                <button type="submit" class="btn btn-sm btn-danger">Confirm Denial</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center py-5">
                                <i class="bi bi-clipboard-check text-muted display-4"></i>
                                <p class="text-muted mt-2">No pending applications at the moment.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
            <h4>Total Approved Contesters: ${totalApproved}</h4>
            <table class="table table-bordered">
				    <thead>
				        <tr>
				            <th>Name</th>
				            <th>Position</th>
				            <th>Total Votes</th>
				        </tr>
				    </thead>
				    <tbody>
				        <c:forEach var="c" items="${approvedContesterVote}">
				            <tr>
				                <td>${c.user.fullName}</td>
				                <td>${c.position}</td>
				                <td>
				                    <c:choose>
				                        <c:when test="${voteMap[c.id] != null}">
				                            ${voteMap[c.id]}
				                        </c:when>
				                        <c:otherwise>
				                            0
				                        </c:otherwise>
				                    </c:choose>
				                </td>
				            </tr>
				        </c:forEach>
				    </tbody>
				</table>

        </div>

        <div class="col-lg-4">
            <div class="card shadow-sm mb-4">
                <div class="card-header bg-white fw-bold">Admin Quick Links</div>
                <div class="list-group list-group-flush small">
                    <a href="${root}/admin/users" class="list-group-item list-group-item-action"><i class="bi bi-person-plus me-2"></i>Manage All Users</a>
                     <a href="${root}/admin/contesters" class="list-group-item list-group-item-action"><i class="bi bi-person-plus me-2"></i>Manage All Contesters</a>
                    <a href="#" class="list-group-item list-group-item-action"><i class="bi bi-gear me-2"></i>Global Election Settings</a>
                    <a href="#" class="list-group-item list-group-item-action"><i class="bi bi-shield-lock me-2"></i>Security Logs</a>
                </div>
            </div>

            <div class="card shadow-sm border-0 bg-dark text-white p-3">
                <h6 class="fw-bold mb-2">Live Audit Trail</h6>
                <div style="font-family: monospace; font-size: 0.75rem; opacity: 0.8;">
                    [15:42:01] Admin logged in<br>
                    [15:43:10] User #402 applied for President<br>
                    [15:45:22] System check: OK
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="../fragment/footer.jsp" %>

</body>
</html>
