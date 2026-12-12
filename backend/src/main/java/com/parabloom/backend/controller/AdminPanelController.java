package com.parabloom.backend.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/** Serves the static French admin panel located in resources/static/admin. */
@Controller
public class AdminPanelController {

    @GetMapping({"/admin", "/admin/"})
    public String admin() {
        return "forward:/admin/index.html";
    }

    @GetMapping("/")
    public String root() {
        return "redirect:/admin";
    }

    /** Landing page for the tokenised reset link sent by e-mail. */
    @GetMapping("/reset-password")
    public String resetPassword() {
        return "forward:/reset-password.html";
    }
}
