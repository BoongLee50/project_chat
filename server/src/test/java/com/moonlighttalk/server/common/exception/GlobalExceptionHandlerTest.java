package com.moonlighttalk.server.common.exception;

import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.async.AsyncRequestNotUsableException;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.forwardedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class GlobalExceptionHandlerTest {

    @RestController
    static class Broken {
        @GetMapping("/disconnected")
        String disconnected() throws Exception {
            throw new AsyncRequestNotUsableException("ServletOutputStream failed to write: Connection reset by peer");
        }

        @GetMapping("/bug")
        String bug() {
            throw new IllegalStateException("진짜 오류");
        }
    }

    private final MockMvc mvc = MockMvcBuilders.standaloneSetup(new Broken())
            .setControllerAdvice(new GlobalExceptionHandler())
            .build();

    @Test
    void 받던_폰이_끊은_것은_장애로_다루지_않는다() throws Exception {
        mvc.perform(get("/disconnected"))
                .andExpect(status().isOk())
                .andExpect(content().string(""))
                .andExpect(forwardedUrl(null));
    }

    @Test
    void 진짜_오류는_그대로_500이다() throws Exception {
        mvc.perform(get("/bug")).andExpect(status().isInternalServerError());
    }
}
