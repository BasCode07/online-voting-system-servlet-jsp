<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />

<nav
	class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top shadow">
	<div class="container">
		<a class="navbar-brand fw-bold" href="${root}/"> <i
			class="bi bi-check2-square text-primary me-2"></i>VOTING SYSTEM
		</a>

		<button class="navbar-toggler" type="button"
			data-bs-toggle="offcanvas" data-bs-target="#sideMenu"
			aria-controls="sideMenu">
			<span class="navbar-toggler-icon"></span>
		</button>

		<div class="offcanvas offcanvas-end text-bg-dark" tabindex="-1"
			id="sideMenu" aria-labelledby="sideMenuLabel">

			<div class="offcanvas-header">
				<h5 class="offcanvas-title" id="sideMenuLabel">Navigation</h5>
				<button type="button" class="btn-close btn-close-white"
					data-bs-dismiss="offcanvas" aria-label="Close"></button>
			</div>

			<div class="offcanvas-body">
				<ul
					class="navbar-nav justify-content-end flex-grow-1 pe-3 align-items-center">
					<li class="nav-item"><a class="nav-link" href="${root}/">Home</a></li>
					<li class="nav-item"><a class="nav-link" href="#">About</a></li>

					<c:choose>

						
						<c:when test="${empty sessionScope.userId}">
							<li class="nav-item"><a class="nav-link"
								href="${root}/auth/login">Login</a></li>
							<li class="nav-item ms-lg-2"><a
								class="btn btn-primary btn-sm px-4 rounded-pill"
								href="${root}/auth/register/voter">Register</a></li>
						</c:when>

						
						<c:when test="${sessionScope.role == 'ADMIN'}">
							<li class="nav-item"><a
								class="nav-link text-warning fw-bold"
								href="${root}/admin/dashboard">Admin Panel</a></li>
							<li class="nav-item"><a
								class="btn btn-outline-danger btn-sm ms-lg-2"
								href="${root}/auth/logout">Logout</a></li>
						</c:when>

					
						<c:when test="${sessionScope.role == 'USER'}">
							<li class="nav-item"><a
								class="nav-link text-warning fw-bold"
								href="${root}/voter/dashboard">Dashboard</a></li>
							<li class="nav-item"><a
								class="btn btn-outline-danger btn-sm ms-lg-2"
								href="${root}/auth/logout">Logout</a></li>
						</c:when>

					</c:choose>

				</ul>
			</div>
		</div>
	</div>
</nav>