<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="../fragment/head.jsp"%>
    <title>Apply for Contest | Voter Portal</title>
    <style>
        body { background-color: #f8f9fa; }
        .application-card { border: none; border-radius: 12px; }
        .form-label { font-weight: 600; color: #495057; }
        /* Professional focus effect for textarea */
        .form-control:focus { border-color: #0d6efd; box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.1); }
        .btn-apply { padding: 12px; font-weight: 600; font-size: 1.1rem; }
    </style>
</head>
<body>
    <%@ include file="../fragment/navbar.jsp"%>

    <div class="container py-5">
        <div class="row justify-content-center">
            <div class="col-12 col-md-10 col-lg-8">

                    <c:if test="${not empty sessionScope.flash}">
                    <div class="alert fw-bold alert-${sessionScope.flash.type} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi bi-exclamation-circle-fill me-2"></i>${sessionScope.flash.text}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <c:remove var="flash" scope="session" />
                </c:if>

                <div class="card application-card shadow-sm">
                    <div class="card-body p-4 p-md-5">
                        <div class="text-center mb-4">
                            <h2 class="fw-bold text-primary">Contest Application</h2>
                            <p class="text-muted">Fill out the form below to submit your candidacy</p>
                        </div>

                        <form id="registrationForm" method="post" action="${root}/contest/apply" class="needs-validation">

                            <div class="row g-4">
                                <div class="col-md-6">
                                    <label class="form-label">Position of Interest</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-light"><i class="bi bi-person-badge"></i></span>
                                        <select name="position" class="form-select" required>
                                            <option value="" selected disabled>-- Choose Position --</option>
                                            <c:forEach var="positionEnum" items="${positions}">
                                                <option value="${positionEnum.name()}"
                                                    ${param.positions == positionEnum.name() ? 'selected' : ''}>
                                                    ${positionEnum.displayName}
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="form-text">Select the role you are contesting for.</div>
                                </div>

                                <div class="col-12">
                                    <label class="form-label" for="message">Statement of Purpose</label>
                                    <textarea id="message" 
                                              name="positionReason" 
                                              class="form-control" 
                                              rows="6" 
                                              placeholder="Briefly explain why you are qualified for this position..." 
                                              required></textarea>
                                    <div class="form-text">Your reason helps voters understand your platform.</div>
                                </div>
                            </div>

                            <div class="d-grid gap-2 mt-5">
                                <button type="submit" id="submitBtn" class="btn btn-primary btn-apply" disabled>
                                    <span id="btnText">Submit Application</span>
                                    <span id="btnSpinner" class="spinner-border spinner-border-sm d-none" role="status" aria-hidden="true"></span>
                                </button>
                                <a href="${root}/dashboard" class="btn btn-link btn-sm text-decoration-none text-muted">Cancel and return</a>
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