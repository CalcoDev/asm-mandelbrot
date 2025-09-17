#include "glad/glad.h"
#include "glfw/glfw3.h"

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

int window_width = 800;
int window_height = 600;
const char* window_title = "mandelbrot";

GLFWwindow* window;

#define i32 int
#define u64 unsigned long long

typedef struct str8
{
  const char* buffer;
  i32 length;
} str8;

#define str8_fmt "%.*s"
#define str8_arg(s) (s).length, (s).buffer

#define str8_empty() (str8) {NULL, 0};

#define str8_make(s) (str8) {s, strlen(s)}
#define str8_make_buffer(buffer) (str8) {buffer, sizeof(buffer)}

str8 slurp_file(char* path)
{
  i32 slen = 0;
  char* sbuf = NULL;

  FILE* f = fopen(path, "rb");
  if (f == NULL)
    goto error;
  
  if (fseek(f, 0, SEEK_END) < 0)
    goto error;
  
  slen = ftell(f);
  if (slen < 0)
    goto error;
  
  sbuf = malloc(slen + 4);
  if (sbuf == NULL)
    goto error;
  
  if (fseek(f, 0, SEEK_SET) < 0)
    goto error;
  
  u64 n = fread(sbuf, 1, slen, f);
  if (n != (u64) slen)
    goto error;
  sbuf[slen] = '\0';
  
  if (ferror(f))
    goto error;
  
  fclose(f);
  return (str8) { sbuf, n };

error:
  if (f)
    fclose(f);
  
  if (sbuf)
    free(sbuf);
  
  return str8_empty();
}

int main() {
    str8 f = slurp_file("res/shaders/mandelbrot/mandelbrot.fs");
    // printf("%s", f.buffer);
    // printf("%d", f.length);
}

int _main() {
    glfwInit();

    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
    glfwWindowHint(GLFW_RESIZABLE, GLFW_FALSE);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    window = glfwCreateWindow(
        window_width,
        window_height,
        window_title,
        NULL, NULL
    );

    glfwMakeContextCurrent(window);
    gladLoadGLLoader((GLADloadproc)glfwGetProcAddress);
    gladLoadGL();

    while(!glfwWindowShouldClose(window)) {
        glfwPollEvents();

        glClearColor(0.2f, 0.2f, 0.8f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT);

        glfwSwapBuffers(window);
    }

    glfwTerminate();

    return 0;
}

/*


void key_cb(GLFWwindow* wnd, int key, int scancode, int action, int mods) {
  if(action == GLFW_RELEASE)
    return;

  float vel = pow(2.0, -(zoom - 5.0));

  if(key == GLFW_KEY_W)
    pos_y -= vel;
  if(key == GLFW_KEY_S)
    pos_y += vel;
  if(key == GLFW_KEY_A)
    pos_x += vel;
  if(key == GLFW_KEY_D)
    pos_x -= vel;
}


*/