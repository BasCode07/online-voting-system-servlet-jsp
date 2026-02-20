package com.bascode.controller.auth;


import jakarta.persistence.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.validation.*;
import org.mindrot.jbcrypt.BCrypt;

import com.bascode.model.entity.User;
import com.bascode.model.enums.Role;
import com.bascode.model.enums.State;
import com.bascode.util.EmailUtil;
import com.bascode.util.FlashMessage;

import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Handles registration of VOTERS only.
 * Contesters use a separate servlet.
 */
@WebServlet("/auth/register/voter")
public class VoterRegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final SecureRandom random = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setAttribute("title", "Voter Registration");
        req.setAttribute("states", State.values());

        req.getRequestDispatcher("/WEB-INF/views/auth/register-voter.jsp")
                .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // ===== SAFELY READ PARAMETERS =====
        String firstname = request.getParameter("firstname");
        String lastname = request.getParameter("lastname");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String dobStr = request.getParameter("dateOfBirth");
        String stateStr = request.getParameter("state");
        String country = request.getParameter("country");

        User user = new User();

        // ===== SAFE BIRTH YEAR PARSE =====
        LocalDate dob = LocalDate.parse(dobStr);

        // ===== PASSWORD MATCH CHECK =====
        if (!password.equals(confirmPassword)) {
            showForm(request, response, user, "Passwords do not match.");
            return;
        }

        // ===== SET USER FIELDS =====
        user.setFirstName(firstname);
        user.setLastName(lastname);
        user.setFullName(firstname +" "+ lastname); 
        user.setEmail(email);
        user.setPasswordHash(BCrypt.hashpw(password, BCrypt.gensalt()));
        user.setDateOfBirth(dob);
        user.setCountry(country);
        user.setRole(Role.USER);
        user.setEmailVerified(false);
        user.setCreatedAt(LocalDateTime.now());

        // ===== STATE ENUM SAFE CONVERSION =====
        try {
            user.setState(State.valueOf(stateStr));
        } catch (Exception e) {
            showForm(request, response, user, "Invalid state selected.");
            return;
        }

        // ===== GENERATE 6 DIGIT CODE =====
        int code = random.nextInt(900000) + 100000;
        user.setVerificationCode(String.valueOf(code));

        // ===== BEAN VALIDATION =====
        Validator validator = Validation
                .buildDefaultValidatorFactory()
                .getValidator();

        Set<ConstraintViolation<User>> violations =
                validator.validate(user);

        if (!violations.isEmpty()) {
            Map<String, String> errorMap = new HashMap<>();
            for (ConstraintViolation<User> v : violations) {
                errorMap.put(v.getPropertyPath().toString(),
                        v.getMessage());
            }
            request.setAttribute("errorMap", errorMap);
            showForm(request, response, user,
                    "Please correct the errors.");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            // ===== EMAIL UNIQUENESS CHECK =====
            Long count = em.createQuery(
                    "SELECT COUNT(u) FROM User u WHERE u.email = :email",
                    Long.class)
                    .setParameter("email", email)
                    .getSingleResult();

            if (count > 0) {
                showForm(request, response, user,
                        "Email already registered.");
                return;
            }

            em.getTransaction().begin();
            em.persist(user);
            em.getTransaction().commit();
            FlashMessage.success(request, "Registration successful. verification code sent to the provided email");
           
            // ===== SEND VERIFICATION EMAIL =====
            EmailUtil.sendVerificationEmail(
                    email, user.getVerificationCode());           
            response.sendRedirect(
                    request.getContextPath() + "/auth/verify");

        } catch (Exception e) {

            if (em.getTransaction().isActive())
                em.getTransaction().rollback();
            e.printStackTrace();
            showForm(request, response, user,
                    "System error occurred.");

        } finally {
            em.close();
        }
    }

    private void showForm(HttpServletRequest req,
                          HttpServletResponse resp,
                          User user,
                          String errorMsg)
            throws ServletException, IOException {

        req.setAttribute("states", State.values());
        req.setAttribute("user", user);
        req.setAttribute("error", errorMsg);

        req.getRequestDispatcher(
                "/WEB-INF/views/auth/register-voter.jsp")
                .forward(req, resp);
    }
}


