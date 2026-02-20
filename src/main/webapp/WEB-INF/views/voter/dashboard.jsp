<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="en">
<head>
<%@ include file="../fragment/head.jsp"%>
<link rel="stylesheet" href="${root}/css/user-dashboard.css">
<title>Dashboard | Voter Portal</title>
</head>
<body class="d-flex flex-column min-vh-100">
	<%@ include file="../fragment/navbar.jsp"%>

	<div class="dashboard-header shadow-sm">
		<div
			class="container d-flex justify-content-between align-items-center">
			<div>
				<h2 class="h4 mb-0 text-gray-800">Welcome,
					${sessionScope.fullname}</h2>
				<span
					class="badge bg-primary-subtle text-primary border border-primary-subtle small mb-2">Voter
					ID: #00${sessionScope.userId}</span>
			</div>
			<div class="d-flex gap-2">
				<a href="${root}/profile"
					class="btn btn-sm btn-white border shadow-sm px-3"> <i
					class="bi bi-gear me-1"></i> Settings
				</a>
				<c:choose>


					<c:when test="${!isEligibleToVote}">
						<span class="badge bg-warning"> Under 18 – Cannot Apply </span>
					</c:when>


					<c:when test="${activeApplication != null}">
						<button class="btn btn-sm btn-secondary shadow-sm px-3" disabled>
							Application Submitted</button>
					</c:when>

					<c:otherwise>
						<a href="${root}/contest/apply"
							class="btn btn-sm btn-primary shadow-sm px-3"> Apply to
							Contest </a>
					</c:otherwise>

				</c:choose>

			</div>
		</div>
	</div>

	<c:if test="${not empty sessionScope.flash}">
		<div
			class="alert alert-${sessionScope.flash.type} alert-dismissible fade show mb-4"
			role="alert">
			<i class="bi bi-exclamation-circle-fill me-2"></i>
			${sessionScope.flash.text}
			<button type="button" class="btn-close" data-bs-dismiss="alert"
				aria-label="Close"></button>
		</div>
		<c:remove var="flash" scope="session" />
	</c:if>


	<div class="container mb-5">
		<div class="row g-4">
			<div class="col-lg-8">
				<h5 class="mb-4 fw-bold text-dark">
					<i class="bi bi-box-seam me-2"></i>Active Ballots
				</h5>

				<c:forEach var="position" items="${positions}">
					<div class="card position-card shadow-sm">
						<div class="card-header bg-white py-3">
							<h6 class="m-0 fw-bold text-primary">${position.displayName}</h6>
						</div>
						<div class="card-body">
							<c:choose>
								<c:when test="${not empty groupedContesters[position]}">
									<div class="list-group list-group-flush">
										<c:forEach var="contester"
											items="${groupedContesters[position]}">
											<div
												class="list-group-item contester-item py-3 px-0 border-0 border-bottom">
												<div class="d-flex align-items-center">
													<div class="avatar-placeholder me-3">
														${contester.user.firstName.substring(0,1)}${contester.user.lastName.substring(0,1)}
													</div>
													<div class="flex-grow-1">
														<h6 class="mb-0 fw-bold">${contester.user.firstName}
															${contester.user.lastName}</h6>
														<span>Reason: </span>
														<p class="text-muted small mb-0">${contester.reasonForPosition}</p>
													</div>


													<c:choose>
														<c:when test="${votedPositions.contains(position)}">
															<button type="button"
																class="btn btn-sm btn-secondary rounded-pill px-4"
																disabled>Already Voted</button>
														</c:when>

														<c:otherwise>
															<form method="post" action="${root}/vote/cast">
																<input type="hidden" name="contesterId"
																	value="${contester.id}" />

																<button type="submit"
																	class="btn btn-sm btn-outline-primary rounded-pill px-4"
																	${!isEligibleToVote ? 'disabled' : ''}
																	${!isEligibleToVote ? 'title="You must be at least 18 years old to vote."' : ''}>
																	Vote</button>
															</form>
														</c:otherwise>
													</c:choose>
												</div>
											</div>
										</c:forEach>
									</div>
								</c:when>
								<c:otherwise>
									<p class="text-muted small text-center my-3">No candidates
										for this position yet.</p>
								</c:otherwise>
							</c:choose>
						</div>
					</div>
				</c:forEach>
			</div>

			<div class="col-lg-4">
				<div class="card user-status-card shadow-sm mb-4 mt-3">
					<div class="card-body">
						<h6 class="fw-bold mb-3">Application Status</h6>
						<c:choose>
							<c:when test="${activeApplication != null}">
								<div class="d-flex align-items-center mb-2">
									<span
										class="badge 
							                ${activeApplication.status == 'APPROVED' ? 'bg-success' : 'bg-warning'} me-2">
										${activeApplication.status} </span> <span class="small text-muted">
										${activeApplication.position.displayName} </span>
								</div>

								<button class="btn btn-sm btn-secondary w-100" disabled>
									Application Locked</button>
							</c:when>
							<c:when test="${!isEligibleToVote}">
								<span class="badge bg-warning"> Under 18 – Cannot Apply </span>
							</c:when>

							<c:when test="${lastRejected != null}">
								<div class="alert alert-danger py-2 small">Application
									Rejected</div>

								<a href="${root}/contest/apply"
									class="btn btn-sm btn-outline-primary w-100"> Apply Again </a>
							</c:when>

							<c:otherwise>
								<p class="small text-muted mb-3">You haven't applied for any
									position yet.</p>

								<a href="${root}/contest/apply"
									class="btn btn-sm btn-primary w-100"> Apply Now </a>
							</c:otherwise>

						</c:choose>
					</div>
				</div>

				<div class="card stat-card shadow-sm mb-4">
					<div class="card-body">
						<div
							class="text-xs font-weight-bold text-primary text-uppercase mb-1">Total
							Participation</div>
						<div class="h5 mb-0 fw-bold text-gray-800">1,240 Voters</div>
					</div>
				</div>

				<div class="card shadow-sm p-3">
					<h6 class="fw-bold border-bottom pb-2 mb-3">Notices</h6>
					<div class="small">
						<p class="mb-2 text-danger">
							<i class="bi bi-clock me-1"></i> Deadline: 14th Feb
						</p>
						<p class="mb-0 text-muted">
							<i class="bi bi-shield-check me-1"></i> Data is encrypted.
						</p>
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
								<td><c:choose>
										<c:when test="${voteMap[c.id] != null}">
                            ${voteMap[c.id]}
                        </c:when>
										<c:otherwise>
                            0
                        </c:otherwise>
									</c:choose></td>
							</tr>
						</c:forEach>
					</tbody>
				</table>
			</div>
		</div>
	</div>

	<%@ include file="../fragment/footer.jsp"%>
</body>
</html>