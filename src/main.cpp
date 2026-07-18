#include "raylib.h"

int main() {
    constexpr int screenWidth = 400;
    constexpr int screenHeight = 400;

    InitWindow(screenWidth, screenHeight, "C++ Tetris");
    SetTargetFPS(60);

    while (!WindowShouldClose()) {
        BeginDrawing();
        ClearBackground(GRAY);

        // A square, as promised by the README.
        DrawRectangle(screenWidth / 2 - 50, screenHeight / 2 - 50, 100, 100, SKYBLUE);

        EndDrawing();
    }

    CloseWindow();
    return 0;
}
