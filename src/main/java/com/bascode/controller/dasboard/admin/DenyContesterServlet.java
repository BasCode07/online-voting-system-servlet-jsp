package com.bascode.controller.dasboard.admin;

import java.io.IOException;

import com.bascode.model.entity.Contester;
import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Role;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/deny")
public class DenyContesterServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        String idParam = request.getParameter("id");
        String reason = request.getParameter("reason");

        if (idParam == null || idParam.isBlank() ||
            reason == null || reason.isBlank()) {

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

            if (contester == null ||
                contester.getStatus() != ContesterStatus.PENDING) {

                em.getTransaction().rollback();
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                return;
            }

            contester.setStatus(ContesterStatus.DENIED);
            contester.setRejectionReason(reason.trim());
            em.getTransaction().commit();
            FlashMessage.success(request, "Contester "
                    +contester.getUser().getFullName()+" is denied for "+contester.getPosition());

        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            FlashMessage.error(request, "Failed to denied this contentester");
        } finally {
            em.close();
        }

        response.sendRedirect(request.getContextPath() + "/admin/dashboard");
    }
}
