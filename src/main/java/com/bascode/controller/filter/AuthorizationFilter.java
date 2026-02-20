package com.bascode.controller.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.bascode.model.entity.User;
import com.bascode.model.enums.Role;


/**
 * AuthorizationFilter
 *
 * This filter enforces role-based access control.
 * Even if a user is logged in, they must have
 * the correct role to access certain URLs.
 */
@WebFilter(urlPatterns = {"/admin/*"})
public class AuthorizationFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain
    ) throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        HttpSession session = httpRequest.getSession(false);
        
        if (session == null ||
                session.getAttribute("userId") == null ||
                session.getAttribute("role") != Role.ADMIN) {
        	httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

        chain.doFilter(request, response);
    }
}

