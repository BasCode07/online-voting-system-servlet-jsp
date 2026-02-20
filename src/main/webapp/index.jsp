<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/views/fragment/head.jsp" %>
    <style>
        .hero-section {
            background: linear-gradient(135deg, #1e3a8a 0%, #3b82f6 100%);
            color: white;
            padding: 100px 0;
            margin-bottom: 60px;
            border-radius: 0 0 50px 50px;
        }
        .feature-card {
            border: none;
            transition: transform 0.3s ease;
            border-radius: 15px;
        }
        .feature-card:hover {
            transform: translateY(-10px);
        }
        .icon-box {
            width: 60px;
            height: 60px;
            background: rgba(59, 130, 246, 0.1);
            color: #3b82f6;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 12px;
            margin: 0 auto 20px;
            font-size: 1.5rem;
        }
        .btn-hero {
            padding: 12px 30px;
            font-weight: 600;
            border-radius: 50px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/views/fragment/navbar.jsp" %>

<header class="hero-section text-center shadow">
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-8">
                <h1 class="display-3 fw-bold mb-4">
                    Empowering Democracy through Technology
                </h1>
                <p class="lead mb-5 opacity-90">
                    A secure, transparent, and reliable platform for modern elections. 
                    Cast your vote from anywhere in the world with confidence.
                </p>
            
                
                <c:choose>

    <c:when test="${empty sessionScope.userId}">
         <div class="d-flex justify-content-center gap-3">
                        <a href="${root}/auth/login"
                           class="btn btn-light btn-hero text-primary shadow">
                           Get Started
                        </a>
                        <a href="${root}/auth/register/voter"
                           class="btn btn-outline-light btn-hero">
                           Create Account
                        </a>
                    </div>
    </c:when>

    <c:when test="${sessionScope.role == 'USER'}">
        <a href="${root}/voter/dashboard"
           class="btn btn-light btn-hero text-primary shadow">
           Go to Dashboard
        </a>
    </c:when>

    <c:when test="${sessionScope.role == 'ADMIN'}">
        <a href="${root}/admin/dashboard"
           class="btn btn-warning btn-hero shadow">
           Go to Admin Panel
        </a>
    </c:when>

</c:choose>

            </div>
        </div>
    </div>
</header>


<div class="container mb-5 mt-n5">
    <div class="row justify-content-center">
        <div class="col-lg-10">
            <div class="card shadow-lg border-0 rounded-4">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center border-bottom-0">
                    <h4 class="fw-bold text-dark mb-0">
                        <i class="bi bi-bar-chart-fill text-primary me-2"></i>Live Election Standings
                    </h4>
                    <span class="badge bg-success-subtle text-success border border-success rounded-pill px-3 py-2 d-flex align-items-center">
                        <span class="spinner-grow spinner-grow-sm me-2" role="status"></span>
                        LIVE UPDATES
                    </span>
                </div>
                
                <div class="card-body p-4">
                    <c:choose>
                        <c:when test="${not empty positions}">
                            <div class="row g-4">
                                <c:forEach var="position" items="${positions}">
                                    <div class="col-md-6">
                                        <div class="p-3 border rounded-3 bg-light-subtle h-100">
                                            <h6 class="fw-bold text-uppercase text-muted small mb-3">${position.displayName}</h6>
                                            
                                            <c:forEach var="candidate" items="${results[position]}">
                                                <div class="mb-3">
                                                    <div class="d-flex justify-content-between mb-1">
                                                        <span class="fw-semibold small">${candidate.fullName}</span>
                                                        <span class="text-primary fw-bold small">${candidate.voteCount} Votes</span>
                                                    </div>
                                                    <div class="progress" style="height: 10px;">
                                                        <div class="progress-bar progress-bar-striped progress-bar-animated" 
                                                             role="progressbar" 
                                                             style="width: ${candidate.votePercentage}%" 
                                                             aria-valuenow="${candidate.votePercentage}" 
                                                             aria-valuemin="0" 
                                                             aria-valuemax="100">
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                            
                                            <c:if test="${empty results[position]}">
                                                <p class="text-muted small italic mb-0">No votes recorded yet.</p>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center py-4">
                                <p class="text-muted mb-0">Election results will appear here once voting begins.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
                
                <div class="card-footer bg-light border-0 text-center py-3">
                
                  <c:if test="${empty sessionScope.userId}">
         			<a href="${root}/auth/login" class="btn btn-primary btn-sm rounded-pill px-4">Login to Cast Your Vote</a>
    			</c:if>
                    
                </div>
            </div>
        </div>
    </div>
</div>

<div class="container mb-5">
    <div class="row g-4 text-center">
        <div class="col-md-4">
            <div class="card feature-card shadow-sm h-100 p-4">
                <div class="icon-box"><i class="bi bi-shield-lock-fill"></i></div>
                <h4 class="fw-bold">Secure Voting</h4>
                <p class="text-muted">Advanced encryption ensures that your vote remains private and tamper-proof.</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card feature-card shadow-sm h-100 p-4">
                <div class="icon-box"><i class="bi bi-lightning-charge-fill"></i></div>
                <h4 class="fw-bold">Real-time Results</h4>
                <p class="text-muted">Monitor election progress and see instantaneous result tallies as they happen.</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card feature-card shadow-sm h-100 p-4">
                <div class="icon-box"><i class="bi bi-people-fill"></i></div>
                <h4 class="fw-bold">User Friendly</h4>
                <p class="text-muted">Designed for everyone. A simple interface makes participating in democracy easy.</p>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/fragment/footer.jsp" %>
</body>
</html>
