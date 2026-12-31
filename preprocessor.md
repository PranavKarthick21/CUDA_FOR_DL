# C/C++ Preprocessor and Macros
## A detailed guide using CUDA_CHECK as an example

---

# 1. What is the C/C++ Preprocessor?

Before C++ code reaches the actual compiler, it passes through a stage called **preprocessing**.

The preprocessor handles instructions beginning with `#`. These instructions are called preprocessor directives.

Some common directives are:

| Directive | Purpose |
|---|---|
| `#include` | Includes another file |
| `#define` | Defines a macro |
| `#undef` | Removes a macro definition |
| `#ifdef` | Checks whether a macro is defined |
| `#ifndef` | Checks whether a macro is not defined |
| `#if` | Performs a conditional preprocessing check |
| `#else` | Alternative preprocessing branch |
| `#elif` | Another conditional preprocessing branch |
| `#endif` | Ends a conditional preprocessing block |
| `#pragma` | Gives compiler-specific instructions |

The preprocessor is not the same as the C++ compiler.

It performs transformations on the source code before normal compilation begins.

For example:

```cpp
#define PI 3.14159

int main() {
    float radius = 5;
    float area = PI * radius * radius;
}
```

Before compilation, the preprocessor replaces `PI` with `3.14159`.

The compiler effectively receives:

```cpp
int main() {
    float radius = 5;
    float area = 3.14159 * radius * radius;
}
```

This process is called **macro expansion**.

An important distinction:

The preprocessor performs textual substitutions according to its rules. It does not understand the meaning of your C++ program in the same way the compiler does.

---

# 2. Object-like Macros

The simplest type of macro is an object-like macro.

Syntax:

```cpp
#define NAME replacement
```

Example:

```cpp
#define PI 3.14159
#define MAX_SIZE 1024
#define BUFFER_SIZE 4096
```

Whenever the preprocessor encounters one of these names, it replaces it with its corresponding replacement text.

Example:

```cpp
int buffer[MAX_SIZE];
```

Becomes:

```cpp
int buffer[1024];
```

These macros don't accept arguments.

They are useful for defining constants and configuration values, although modern C++ often prefers `constexpr` for typed constants.

For example:

```cpp
constexpr float PI = 3.14159f;
```

Unlike a macro, `constexpr` is understood by the C++ compiler and has a type.

---

# 3. Function-like Macros

Now we get to the interesting part.

A function-like macro accepts arguments.

Syntax:

```cpp
#define MACRO_NAME(argument1, argument2) replacement
```

Example:

```cpp
#define SQUARE(x) ((x) * (x))
```

Usage:

```cpp
int result = SQUARE(5);
```

The preprocessor substitutes `x` with `5`.

The resulting code is:

```cpp
int result = ((5) * (5));
```

The result is 25.

Notice something important:

`SQUARE` looks like a function, but it isn't a real C++ function.

It is a macro.

There is no function call at runtime. The preprocessor replaces the macro before compilation.

Compare:

```cpp
int square(int x) {
    return x * x;
}
```

This is an actual C++ function.

Whereas:

```cpp
#define SQUARE(x) ((x) * (x))
```

is a preprocessor macro.

## 3.1 What does the argument name mean?

Consider:

```cpp
#define CUDA_CHECK(call) ...
```

The `call` inside the parentheses is simply the name of a macro parameter.

It could have been called anything:

```cpp
#define CUDA_CHECK(x) ...
```

or:

```cpp
#define CUDA_CHECK(expression) ...
```

All three are equivalent in principle.

When you write:

```cpp
CUDA_CHECK(cudaMalloc(&d_A, size));
```

The preprocessor substitutes:

`call` → `cudaMalloc(&d_A, size)`

The name `call` has no special meaning to C++ or CUDA.

It is simply a placeholder.

---

# 4. Macro Argument Substitution

Consider:

```cpp
#define ADD(x, y) x + y
```

Usage:

```cpp
int result = ADD(5, 10);
```

After expansion:

```cpp
int result = 5 + 10;
```

The preprocessor replaces each occurrence of the macro parameters with the corresponding arguments.

However, this introduces an important problem.

## 4.1 Why parentheses around macro arguments matter

Consider:

```cpp
#define MULTIPLY(x) x * 2
```

Now:

```cpp
int result = MULTIPLY(3 + 4);
```

You might expect:

`(3 + 4) * 2 = 14`

But the preprocessor produces:

```cpp
int result = 3 + 4 * 2;
```

Because multiplication has higher precedence than addition, the result is 11.

This is a macro precedence bug.

The solution:

```cpp
#define MULTIPLY(x) ((x) * 2)
```

Now expansion gives:

```cpp
int result = ((3 + 4) * 2);
```

The result is 14.

**General rule:**

Always parenthesize macro arguments when using them as expressions.

Also parenthesize the entire replacement expression when appropriate.

For example:

```cpp
#define ADD(x, y) ((x) + (y))
```

This is safer than:

```cpp
#define ADD(x, y) x + y
```

---

# 5. Stringification: The # Operator

This is one of the more unusual preprocessor features.

Inside a function-like macro, placing `#` before a macro parameter converts that parameter into a string literal.

Syntax:

```cpp
#parameter
```

Example:

```cpp
#define PRINT(x) std::printf("%s\n", #x)
```

Usage:

```cpp
PRINT(hello_world);
```

The preprocessor produces:

```cpp
std::printf("%s\n", "hello_world");
