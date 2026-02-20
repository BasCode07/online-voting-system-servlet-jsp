<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
<%@ include file="../fragment/head.jsp"%>
<title>${title}</title>
<style>
body {
	background-color: #f8f9fa;
}

.registration-card {
	border: none;
	border-radius: 12px;
}

.form-label {
	font-weight: 600;
	color: #495057;
}

.btn-register {
	padding: 12px;
	font-weight: 600;
	font-size: 1.1rem;
}

.error-feedback {
	font-size: 0.825rem;
}
</style>
</head>
<body>

	<%@ include file="../fragment/navbar.jsp"%>

	<div class="container py-5">
		<div class="row justify-content-center">
			<div class="col-12 col-md-10 col-lg-7">

				<c:if test="${not empty error}">
					<div class="alert alert-danger alert-dismissible fade show mb-4"
						role="alert">
						<i class="bi bi-exclamation-triangle-fill me-2"></i><strong>Error:</strong>
						${error}
						<button type="button" class="btn-close" data-bs-dismiss="alert"
							aria-label="Close"></button>
					</div>
				</c:if>

				<div class="card registration-card shadow-sm">
					<div class="card-body p-4 p-md-5">
						<div class="text-center mb-4">
							<h2 class="fw-bold text-primary">Voter Registration</h2>
							<p class="text-muted">Please fill in your details to create
								an account.</p>
						</div>

						<form id="registrationForm" method="post"
							action="${root}/auth/register/voter" class="needs-validation">

							<div class="row g-3 mb-3">
								<div class="col-md-6">
									<label class="form-label">First Name</label> <input type="text"
										pattern="[A-Za-z\s-]+" title="Letters only" name="firstname"
										value="${user.firstName}"
										class="form-control ${not empty errorMap['firstName'] ? 'is-invalid' : ''}"
										placeholder="John" required>
									<div class="invalid-feedback error-feedback">${errorMap['firstName']}</div>
								</div>

								<div class="col-md-6">
									<label class="form-label">Last Name</label> <input type="text"
										name="lastname" pattern="[A-Za-z\s-]+" title="Letters only"
										value="${user.lastName}"
										class="form-control ${not empty errorMap['lastName'] ? 'is-invalid' : ''}"
										placeholder="Doe" required>
									<div class="invalid-feedback error-feedback">${errorMap['lastName']}</div>
								</div>
							</div>

							<div class="mb-3">
								<label class="form-label">Email Address</label> <input
									type="email" name="email" value="${user.email}"
									class="form-control ${not empty errorMap['email'] ? 'is-invalid' : ''}"
									placeholder="name@example.com" required>
								<div class="invalid-feedback error-feedback">${errorMap['email']}</div>
							</div>

							<div class="row g-3 mb-3">
								<div class="col-md-6">
									<label class="form-label">Password</label>
									<div class="input-group">
										<input type="password" name="password" id="password"
											class="form-control ${not empty errorMap['passwordHash'] ? 'is-invalid' : ''}"
											required>
										<button class="btn btn-outline-secondary toggle-password"
											type="button" data-target="password">
											<i class="bi bi-eye" id="passwordIcon"></i>
										</button>
										<div class="invalid-feedback error-feedback">${errorMap['passwordHash']}</div>
									</div>
								</div>

								<div class="col-md-6">
									<label class="form-label">Confirm Password</label>
									<div class="input-group">
										<input type="password" name="confirmPassword"
											id="confirmPassword" class="form-control" required>
										<button class="btn btn-outline-secondary toggle-password"
											type="button" data-target="confirmPassword">
											<i class="bi bi-eye" id="confirmPasswordIcon"></i>
										</button>
									</div>
								</div>
							</div>

							<div class="row g-3 mb-4">
								<div class="col-md-4">
									<label class="form-label">Date of Birth</label> <input
										type="date" name="dateOfBirth" value="${user.dateOfBirth}"
										class="form-control ${not empty errorMap['birthYear'] ? 'is-invalid' : ''}"
										 required>
									<div class="invalid-feedback error-feedback">${errorMap['dateOfBirth']}</div>
								</div>

								<div class="col-md-4">
									<label class="form-label">Country</label> <select
										name="country" class="form-select bg-light" required>
										<option value="Nigeria" selected>Nigeria</option>
									</select>
								</div>

								<div class="col-md-4">
									<label class="form-label">State</label> <select name="state"
										class="form-select ${not empty errorMap['state'] ? 'is-invalid' : ''}"
										required>
										<option value="">-- Select --</option>
										<c:forEach var="stateEnum" items="${states}">
											<option value="${stateEnum.name()}"
												${param.state == stateEnum.name() ? 'selected' : ''}>
												${stateEnum.displayName}</option>
										</c:forEach>
									</select>
									<div class="invalid-feedback error-feedback">${errorMap['state']}</div>
								</div>
							</div>

							<div class="d-grid gap-2 mt-4">
								<button type="submit" id="submitBtn"
									class="btn btn-primary btn-register" disabled>
									<span id="btnText">Create Account</span> <span id="btnSpinner"
										class="spinner-border spinner-border-sm d-none" role="status"
										aria-hidden="true"></span>
								</button>
							</div>

							<div class="text-center mt-3">
								<p class="text-muted small">
									Already have an account? <a href="${root}/auth/login"
										class="text-decoration-none">Login here</a>
								</p>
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
