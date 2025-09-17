# !/usr/bin/bash

# if gcc -no-pie main.s -o main.out; then
if gcc -no-pie -o bin/main.out main.s lib/glad/glad.c -Ilib -Lbin/lib -lglfw3 -lm -g -O0; then
    echo 'build worked lol'
    echo ''
    ./bin/main.out
else
    echo 'hehe'
fi

#  gcc -o main.out main.c lib/glad/glad.c -Ilib -Lbin/lib -lglfw3 -O2 -lm;  then
