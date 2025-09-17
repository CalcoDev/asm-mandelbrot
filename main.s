// TODO(calco): Figure out what this actually is lmao
.section .note.GNU-stack,"",@progbits

.macro GLCALL func
    mov glad_\func@GOTPCREL(%rip), %rax
    mov (%rax), %rax
    call *%rax
.endm

.section .data
    window_width: .long 800
    window_height: .long 600

.section .rodata
    dbg_print_thing_lol: .string "Thing ???: %d\n"

    float_half: .float 0.5
    float_point_one: .float 0.1
    float_point_zero_zero_one: .float 0.01
    float_two: .float 2.0
    float_five: .float 5.0
    float_neg_one: .float -1.0

    window_title: .string "mASMbrot"

    window_clear_r: .float 0.2
    window_clear_g: .float 0.2
    window_clear_b: .float 0.8
    window_clear_a: .float 1.0

    file_slurp_mode_rb: .string "rb"

    shader_mandelbrot_vs_path: .string "res/shaders/mandelbrot/mandelbrot.vs"
    shader_mandelbrot_fs_path: .string "res/shaders/mandelbrot/mandelbrot.fs"

    main_shader_program_u_position: .string "u_position"
    main_shader_program_u_screen_center: .string "u_screen_center"
    main_shader_program_u_iterations: .string "u_iterations"
    main_shader_program_u_treshold: .string "u_treshold"
    main_shader_program_u_zoom: .string "u_zoom"

    # random stuff
    hello_world: .asciz "Hello world!\n"
    dbg_print_string: .asciz "%s\n"
    dbg_print_num: .asciz "%d\n"
    
    # 
    func_create_shader_error_message: .string "An error occured while compiling shader!\n"

    # 
    vertices:
        .float -1.0, -1.0, 0.0
        .float -1.0,  1.0, 0.0
        .float  1.0,  1.0, 0.0
        .float  1.0, -1.0, 0.0
    _vertices_end:
    .equ SIZEOF_VERTICES, _vertices_end - vertices

    indices:
        .long 0, 1, 2, 2, 3, 0
    _indices_end:
    .equ SIZEOF_INDICES, _indices_end - indices

    init_main_zoom: .float 7.5
    init_main_treshold: .float 2.5
    init_main_pos_x: .float 0.0
    init_main_pos_y: .float 0.0
    init_main_iterations: .long 50


.section .bss
    window_ptr: .skip 8

    func_create_shader_error_info: .skip 1025
    func_create_shader_error_status: .skip 4

    main_shader_program: .skip 4
    main_vao: .skip 4
    main_vbo: .skip 4
    main_ebo: .skip 4

    main_zoom: .skip 4
    main_treshold: .skip 4
    main_pos_x: .skip 4
    main_pos_y: .skip 4
    main_iterations: .skip 4


.section .text
    // TODO(calco): Add all .extern calls here lmfao

.global main
main:
    # function prologue
    push %rbp
    mov %rsp, %rbp
    

    # initialise bss values
    movss init_main_zoom(%rip), %xmm0
    movss %xmm0, main_zoom(%rip)

    movss init_main_treshold(%rip), %xmm0
    movss %xmm0, main_treshold(%rip)

    movss init_main_pos_x(%rip), %xmm0
    movss %xmm0, main_pos_x(%rip)

    movss init_main_pos_y(%rip), %xmm0
    movss %xmm0, main_pos_y(%rip)

    mov init_main_iterations(%rip), %eax
    mov %eax, main_iterations(%rip)


    # hello world
    mov $hello_world, %rdi
    xor %rax, %rax
    call printf


    # glfw init
    call glfwInit

    # glfw window hints
    # version major
    mov $0x00022002, %rdi
    mov $3, %rsi
    call glfwWindowHint
    
    # version minor
    mov $0x00022003, %rdi
    mov $3, %rsi
    call glfwWindowHint

    # opengl profile
    mov $0x00022008, %rdi
    mov $0x00032001, %rsi
    call glfwWindowHint

    # glfwCreateWindow(width, height, title, 0, 0)
    mov window_width, %rdi
    mov window_height, %rsi
    mov $window_title, %rdx
    xor %rcx, %rcx
    xor %r8, %r8
    call glfwCreateWindow
    mov %rax, window_ptr(%rip)

    # glfwMakeContextCurrent(window)
    mov window_ptr(%rip), %rdi
    call glfwMakeContextCurrent

    # gladLoadGLLoader((GLADloadproc)glfwGetProcAddress);
    mov $glfwGetProcAddress, %rdi
    call gladLoadGLLoader

    # gladLoadGL();
    call gladLoadGL


    # setup callbacks

    # glfwSetScrollCallback(window, scroll_cb);   
    mov window_ptr(%rip), %rdi
    lea func_scroll_callback(%rip), %rsi
    call glfwSetScrollCallback

    # glfwSetKeyCallback(window, key_cb);   
    mov window_ptr(%rip), %rdi
    lea func_key_callback(%rip), %rsi
    call glfwSetKeyCallback


    # -=-=-=-= DOING SHADER BUISNESS -=-=-=-=-=-=

    # make vertex shader
    mov $shader_mandelbrot_vs_path, %rdi
    mov $0x8B31, %rsi # GL_VERTEX_SHADER
    call func_create_shader
    mov %eax, %r12d # vert_shader -> %r12d
    
    # make fragment shader
    mov $shader_mandelbrot_fs_path, %rdi
    mov $0x8B30, %rsi # GL_FRAGMENT_SHADER
    call func_create_shader
    mov %eax, %r13d # frag_shader -> %r13d

    // program = glCreateProgram();
    GLCALL glCreateProgram
    mov %eax, %r14d # program -> %r14d

    // glUseProgram(program);
    mov %r14d, %edi
    GLCALL glUseProgram

    // glAttachShader(program, vert_shader);
    mov %r14d, %edi
    mov %r12d, %esi
    GLCALL glAttachShader

    // glAttachShader(program, frag_shader);
    mov %r14d, %edi
    mov %r13d, %esi
    GLCALL glAttachShader

    // glLinkProgram(program);
    mov %r14d, %edi
    GLCALL glLinkProgram

    // glDeleteShader(vert_shader);
    mov %r12d, %edi
    GLCALL glDeleteShader

    // glDeleteShader(frag_shader);
    mov %r13d, %edi
    GLCALL glDeleteShader

    mov %r14d, main_shader_program(%rip)
    
    # -=-=-=-= NO MORE SHADER BUISNESS -=-=-=-=-=
    
    
    
    # -=-=-=-=-=- BUFFER BUISNESS -=-=-=-=-=-=-=-

    // glGenVertexArrays(1, &vao);
    mov $1, %rdi
    lea main_vao(%rip), %rsi
    GLCALL glGenVertexArrays


    // glBindVertexArray(vao);
    mov main_vao(%rip), %rdi
    GLCALL glBindVertexArray

    // glGenBuffers(1, &vbo);
    mov $1, %rdi
    lea main_vbo(%rip), %rsi
    GLCALL glGenBuffers

    // glBindBuffer(GL_ARRAY_BUFFER, vbo);
    mov $0x8892, %rdi # GL_ARRAY_BUFFER
    mov main_vbo(%rip), %rsi
    GLCALL glBindBuffer

    // glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    mov $0x8892, %rdi # GL_ARRAY_BUFFER
    mov $SIZEOF_VERTICES, %rsi
    lea vertices(%rip), %rdx
    mov $0x88E4, %rcx # GL_STATIC_DRAW
    GLCALL glBufferData


    // glGenBuffers(1, &ebo);
    mov $1, %rdi
    lea main_ebo(%rip), %rsi
    GLCALL glGenBuffers

    // glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ebo);
    mov $0x8893, %rdi # GL_ELEMENT_ARRAY_BUFFER
    mov main_ebo(%rip), %rsi
    GLCALL glBindBuffer
    
    // glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof(indices), indices, GL_STATIC_DRAW);
    mov $0x8893, %rdi # GL_ELEMENT_ARRAY_BUFFER
    mov $SIZEOF_INDICES, %rsi
    lea indices(%rip), %rdx
    mov $0x88E4, %rcx # GL_STATIC_DRAW
    GLCALL glBufferData


    // glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 3 * sizeof(float), 0);
    xor %rdi, %rdi # 0 out rdi
    mov $3, %rsi
    mov $0x1406, %rdx # GL_FLOAT
    xor %rcx, %rcx # GL_FALSE
    mov $12, %r8 # 3 * sizeof(float), stride
    xor %r9, %r9 # offset ???
    GLCALL glVertexAttribPointer
    
    // glEnableVertexAttribArray(0);
    xor %rdi, %rdi # 0 out rdi
    GLCALL glEnableVertexAttribArray


    // glBindVertexArray(0);
    xor %rdi, %rdi # 0 out rdi
    GLCALL glBindVertexArray

    // glBindBuffer(GL_ARRAY_BUFFER, 0);
    mov $0x8892, %rdi # GL_ARRAY_BUFFER
    xor %rsi, %rsi # 0 out rdi
    GLCALL glBindBuffer

    // glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    mov $0x8893, %rdi # GL_ELEMENT_ARRAY_BUFFER
    xor %rsi, %rsi # 0 out rdi
    GLCALL glBindBuffer

    # -=-=-=- NO MORE BUFFER BUISNESS =-=-=-=-=-=
    

    # debug print
    // mov $dbg_print_thing_lol, %rdi
    // mov main_shader_program(%rip), %rsi
    // xor %rax, %rax
    // call printf

    // mov $dbg_print_thing_lol, %rdi
    // mov main_vao(%rip), %rsi
    // xor %rax, %rax
    // call printf

    // mov $dbg_print_thing_lol, %rdi
    // mov main_vbo(%rip), %rsi
    // xor %rax, %rax
    // call printf

    // mov $dbg_print_thing_lol, %rdi
    // mov main_ebo(%rip), %rsi
    // xor %rax, %rax
    // call printf

    # debug print sizeof stuff
    // mov $dbg_print_thing_lol, %rdi
    // mov $SIZEOF_INDICES, %rsi
    // xor %rax, %rax
    // call printf

    // mov $dbg_print_thing_lol, %rdi
    // mov $SIZEOF_VERTICES, %rsi
    // xor %rax, %rax
    // call printf

    
    // glUseProgram(program);
    mov main_shader_program(%rip), %rdi
    GLCALL glUseProgram

    // glBindVertexArray(vao);
    mov main_vao(%rip), %rdi
    GLCALL glBindVertexArray

    # window loop
.L.main.window_loop_start:
    # while(!glfwWindowShouldClose(window))
    mov window_ptr(%rip), %rdi
    call glfwWindowShouldClose
    test %rax, %rax
    jne .L.main.window_loop_end

    # glfwPollEvents();
    call glfwPollEvents


    # glClearColor(0.2f, 0.2f, 0.8f, 1.0f);
    movss window_clear_r, %xmm0
    movss window_clear_g, %xmm1
    movss window_clear_b, %xmm2
    movss window_clear_a, %xmm3
    GLCALL glClearColor

    # glClear(GL_COLOR_BUFFER_BIT);
    mov $0x00004000, %rdi
    GLCALL glClear


    # set uniform bs stuff
	// GLuint pos_uni = glGetUniformLocation(program, "position");
    mov main_shader_program(%rip), %rdi
    lea main_shader_program_u_position(%rip), %rsi
    GLCALL glGetUniformLocation

	// glUniform2f(pos_uni, pos_x, pos_y);
    mov %rax, %rdi
    movss main_pos_x(%rip), %xmm0
    movss main_pos_y(%rip), %xmm1
    GLCALL glUniform2f


	// GLuint screen_center_uni = glGetUniformLocation(program, "screen_center");
    mov main_shader_program(%rip), %rdi
    lea main_shader_program_u_screen_center(%rip), %rsi
    GLCALL glGetUniformLocation

	// glUniform2f(screen_center_uni, window_width * 0.5f, window_height * 0.5f);
    mov %rax, %rdi
    
    movss float_half(%rip), %xmm2

    mov window_width(%rip), %eax
    cvtsi2ss %eax, %xmm0
    mulss %xmm2, %xmm0

    mov window_height(%rip), %eax
    cvtsi2ss %eax, %xmm1
    mulss %xmm2, %xmm1

    GLCALL glUniform2f


	// GLuint iterations_uni = glGetUniformLocation(program, "iterations");
    mov main_shader_program(%rip), %rdi
    lea main_shader_program_u_iterations(%rip), %rsi
    GLCALL glGetUniformLocation

	// glUniform1i(iterations_uni, iterations);
    mov %rax, %rdi
    mov main_iterations(%rip), %rsi
    GLCALL glUniform1i


	// GLuint treshold_uni = glGetUniformLocation(program, "treshold");
    mov main_shader_program(%rip), %rdi
    lea main_shader_program_u_treshold(%rip), %rsi
    GLCALL glGetUniformLocation

	// glUniform1f(treshold_uni, treshold);
    mov %rax, %rdi
    movss main_treshold(%rip), %xmm0
    GLCALL glUniform1f


	// GLuint zoom_uni = glGetUniformLocation(program, "zoom");
    mov main_shader_program(%rip), %rdi
    lea main_shader_program_u_zoom(%rip), %rsi
    GLCALL glGetUniformLocation

	// glUniform1f(zoom_uni, pow(2.0, zoom));
    mov %rax, %rdi
    movss main_zoom(%rip), %xmm0
    call exp2f@PLT
    GLCALL glUniform1f


    # glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, 0);
    mov $0x0004, %rdi # GL_TRIANGLES
    mov $6, %rsi # number of indices
    mov $0x1405, %rdx # GL_UNSIGNED_INT
    xor %rcx, %rcx # ????
    GLCALL glDrawElements


    # glfwSwapBuffers(window);
    mov window_ptr(%rip), %rdi
    call glfwSwapBuffers

    jmp .L.main.window_loop_start

.L.main.window_loop_end:
    call glfwTerminate

    # function epilogue
    mov $0, %rdi
    call exit

    mov %rbp, %rsp
    pop %rbp
    ret


# args:
#   - %rdi : filepath
#   - %rsi : shader type
# returns:
#   - opengl shader uint
func_create_shader:
    # prologue
    push %rbp
    mov %rsp, %rbp

    # save caller saved regs
    push %rbx
    push %r12

    mov %rsi, %r12

    # char* vert_source = slurp_file(vert_source_path)
    # filepath is already in rdi
    call func_slurp_file
    mov %rax, %rbx # shader_source -> %rbx

    # uint32 vert = glCreateShader(GL_VERTEX_SHADER)
    // mov %rsi, %rdi
    mov %r12, %rdi
    GLCALL glCreateShader
    mov %eax, %r12d # shader -> %r12d

    // TODO(calco): char** so we need to move %raz (char*) to a char** so we use stack
    # glShaderSource(vert, 1, &vert_source, NULL)
    mov %r12d, %edi
    mov $1, %esi

    // mov %rbx, %rdx
    sub $16, %rsp
    mov %rbx, (%rsp)
    lea (%rsp), %rdx

    xor %rcx, %rcx # 0 out 4th argument
    GLCALL glShaderSource

    add $16, %rsp


    # glCompileShader(vert)
    mov %r12d, %edi
    GLCALL glCompileShader

    # free(shader_source)
    mov %rbx, %rdi
    call free@PLT

    # int status = 0
    # .section .bss func_create_shader_error_status
    # char info_log[1025] = ""
    # .section .bss func_create_shader_error_info

    # glGetShaderiv(vert, GL_COMPILE_STATUS, &status)
    mov %r12d, %edi
    mov $0X8B81, %rsi
    mov $func_create_shader_error_status, %rdx
    GLCALL glGetShaderiv

    // if (!status)
    mov func_create_shader_error_status, %rax
    test %rax, %rax
    je .L.func_create_shader.error

    mov %r12d, %eax
    jmp .L.func_create_shader.no_error

.L.func_create_shader.error:
    // glGetShaderInfoLog(vert, 1024, 0, info_log)
    mov %r12d, %edi
    mov $1024, %esi
    xor %rdx, %rdx # 0 out rdx
    mov $func_create_shader_error_status, %rcx
    GLCALL glGetShaderInfoLog

    // TODO(calco): DO ERROR HANDLING LOL
    //      printf(...)
    mov $func_create_shader_error_message, %rdi
    xor %rax, %rax
    call printf

.L.func_create_shader.no_error:
    # restore caller saved registers
    pop %r12
    pop %rbx

    # epilogue
    mov %rbp, %rsp
    pop %rbp
    ret


# args:
#   - %rdi : vertex shader
#   - %rsi : fragment shader
func_create_shader_program:
    # pass


# args:
#   - %rdi : filepath
# ret: pointer to file contents
func_slurp_file:
    # prologue
    push %rbp
    mov %rsp, %rbp

    # save caller saved
    push %rbx
    push %r12
    push %r13

    # fopen(path, "rb")
    # first arg is already in %rdi
    lea file_slurp_mode_rb(%rip), %rsi
    call fopen@PLT
    test %rax, %rax
    je .L.func_slurp_file.fopen_error
    mov %rax, %rbx # FILE* f -> rbx

    # fseek(f, 0, SEEK_END)
    mov %rbx, %rdi
    xor %esi, %esi
    mov $2, %edx # SEEK_END = 2
    call fseek@PLT
    cmp $0, %eax
    jl .L.func_slurp_file.fseek_error

    # ftell(f)
    mov %rbx, %rdi
    call ftell@PLT
    cmp $0, %eax
    jl .L.func_slurp_file.ftell_error

    # i32 slen -> r13
    mov %eax, %r13d

    // mov $dbg_print_num, %rdi
    // mov %r13, %rsi
    // xor %rax, %rax
    // call printf

    # malloc(slen + 4)
    mov %r13d, %edi
    add $4, %edi # slen + 4
    call malloc@PLT
    test %rax, %rax
    je .L.func_slurp_file.malloc_error
    mov %rax, %r12 # sbuf -> %r12

    # fseek(f, 0, SEEK_SET)
    mov %rbx, %rdi
    xor %rsi, %rsi
    xor %rdx, %rdx # SEEK_SET = 0
    call fseek@PLT
    cmp $0, %edx
    jl .L.func_slurp_file.fseek2_error

    # fread(sbuf, 1, slen, f)
    mov %r12, %rdi
    mov $1, %rsi
    mov %r13d, %edx
    mov %rbx, %rcx
    call fread@PLT
    cmp %rax, %r13 # did we read entire file
    jne .L.func_slurp_file.fread_error

    // # sbuf[slen] = '\0'
    movb $0, (%r12, %r13, 1)

    // # return sbuf
    mov %r12, %rax
    jmp .L.func_slurp_file.no_error

.L.func_slurp_file.fread_error:
    # pass

.L.func_slurp_file.fseek2_error:
    # buffer was allocated, need to free
    mov %r12, %rdi
    call free@PLT

.L.func_slurp_file.malloc_error:
    # nothing was opened, nothing to reverse
    # pass

.L.func_slurp_file.ftell_error:
    # nothing was opened, nothing to reverse
    # pass

.L.func_slurp_file.fseek_error:
    # file was opened, need to close
    mov %rbx, %rdi
    call fclose@PLT

.L.func_slurp_file.fopen_error:
    # nothing was opened, nothing to reverse
    # pass
    
.L.func_slurp_file.no_error:
    # restore caller saved
    pop %r13
    pop %r12
    pop %rbx

    # epilogue
    // mov %rbp, %rsp
    pop %rbp
    ret

# args:
#   - %rdi : window (GLFWwindow*)
#   - %xmm0 : xoffset (double)
#   - %xmm1 : yoffset (double)
.global func_scroll_callback
func_scroll_callback:
    # prologue
    push %rbp
    mov %rsp, %rbp

    // zoom += (float)yoff * 0.1f;
    // if(zoom < 0.01f)
	// zoom = 0.01f;

    # load zoom
    movss main_zoom(%rip), %xmm0 # we don't care about xoff

    # convert yoff (double) to float
    cvtsd2ss %xmm1, %xmm1

    # mult yoff by 0.1
    movss float_point_one(%rip), %xmm2
    mulss %xmm2, %xmm1

    # add yoff to zoom
    addss %xmm1, %xmm0

    # check if clamp zoom
    movss float_point_zero_zero_one(%rip), %xmm1

    comiss %xmm1, %xmm0
    jae .L.func_scroll_callback.skip_set_min_zoom

    # actually clamp
    movss float_point_zero_zero_one(%rip), %xmm0

.L.func_scroll_callback.skip_set_min_zoom:
    movss %xmm0, main_zoom(%rip)

    # epilogue
    mov %rbp, %rsp
    pop %rbp
    ret

# args:
#   - %rdi : window (GLFWwindow*)
#   - %rsi : key (int)
#   - %rdx : scancode (int)
#   - %rcx : action (int)
#   - %r8 : mods (int)
.global func_key_callback
func_key_callback:
    # prologue
    push %rbp
    mov %rsp, %rbp

    # save caller saved registers
    push %rbx
    mov %rsi, %rbx

    // if (action == GLFW_RELEASE) return;
    cmp $0, %rcx # GLFW_RELEASE
    je .L.func_key_callback.return_now

    // float vel = pow(2.0, -(zoom - 5.0))

    # ... - 5.0
    movss main_zoom(%rip), %xmm0
    movss float_five(%rip), %xmm1
    subss %xmm1, %xmm0

    # -(...)
    movss float_neg_one(%rip), %xmm1
    mulss %xmm1, %xmm0

    # pow(2.0, ...)
    call exp2f

    cmp $87, %ebx # GLFW_KEY_W
    je .L.func_key_callback.key_w
    cmp $83, %ebx # GLFW_KEY_S
    je .L.func_key_callback.key_s
    cmp $65, %ebx # GLFW_KEY_A
    je .L.func_key_callback.key_a
    cmp $68, %ebx # GLFW_KEY_D
    je .L.func_key_callback.key_d
    jmp .L.func_key_callback.return_now

.L.func_key_callback.key_w:
    movss main_pos_y(%rip), %xmm1
    subss %xmm0, %xmm1
    movss %xmm1, main_pos_y(%rip)
    jmp .L.func_key_callback.return_now

.L.func_key_callback.key_s:
    movss main_pos_y(%rip), %xmm1
    addss %xmm0, %xmm1
    movss %xmm1, main_pos_y(%rip)
    jmp .L.func_key_callback.return_now

.L.func_key_callback.key_a:
    movss main_pos_x(%rip), %xmm1
    addss %xmm0, %xmm1
    movss %xmm1, main_pos_x(%rip)
    jmp .L.func_key_callback.return_now

.L.func_key_callback.key_d:
    movss main_pos_x(%rip), %xmm1
    subss %xmm0, %xmm1
    movss %xmm1, main_pos_x(%rip)
    jmp .L.func_key_callback.return_now

.L.func_key_callback.return_now:
    # restore caller saved registers
    pop %rbx

    # epilogue
    mov %rbp, %rsp
    pop %rbp
    ret
