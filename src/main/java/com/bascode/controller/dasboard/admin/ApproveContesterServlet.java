package com.bascode.controller.dasboard.admin;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.bascode.model.entity.Contester;
import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Role;
import com.bascode.util.FlashMessage;

@WebServlet("/admin/approve")
public class ApproveContesterServlet extends HttpServlet {

 
	private static final long serialVersionUID = 1L;

	@Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ==============================
        // 1. ADMIN SECURITY CHECK
        // ==============================
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        // ==============================
        // 2. VALIDATE INPUT
        // ==============================
        String idParam = request.getParameter("id");

        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            return;
        }

        Long contesterId = Long.parseLong(idParam);

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            em.getTransaction().begin();

            Contester contester = em.find(Contester.class, contesterId);

            if (contester == null) {
                em.getTransaction().rollback();
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                return;
            }

            // ==============================
            // 3. VALID STATE TRANSITION
            // Only PENDING can be approved
            // ==============================
            if (contester.getStatus() != ContesterStatus.PENDING) {
                em.getTransaction().rollback();
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                return;
            }

            contester.setStatus(ContesterStatus.APPROVED);
            contester.setRejectionReason(null);
            em.getTransaction().commit();
            FlashMessage.success(request, "Contester "
            +contester.getUser().getFullName()+" is Approved for "+contester.getPosition());

        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            FlashMessage.error(request, "Error approving this contester");
			e.printStackTrace();
        } finally {
            em.close();
        }

        response.sendRedirect(request.getContextPath() + "/admin/dashboard");
    }
}

