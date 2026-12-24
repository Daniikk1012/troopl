#set page(margin: 1cm, numbering: "1")
#set heading(numbering: "1.")
#set par(justify: true)
#set text(lang: "en")

#show raw.where(block: true): box.with(inset: 3pt, stroke: gray)
#show raw.where(block: false): box.with(inset: 2pt, stroke: gray)

*TrOOPL specification*

Version 0.3

TrOOPL is a minimal object-oriented programming language with a purely
functional core, where dependency injection, mutability, and capabilities like
I/O and file system access are managed through explicitly passed and constructed
environment objects.

#outline()

#pagebreak()

= Lexical structure

This section describes how a TrOOPL program is split into tokens during
compilation.

== Source text

A TrOOPL source is a sequence of UTF-8 characters.

The following characters are recognized as special characters:

#figure(caption: [Special characters])[
  ```troopl
  ( ) { } [ ] # "
  ```
]

== Comments

`#`, followed by any sequence of characters till the end of the line is a
comment, which is ignored during parsing:

#figure(caption: [Comment example])[
  ```troopl
  # This is a comment
  ```
]

== String literals

`"`, followed by a sequence of non-`"` characters and `""` pairs, up to and
including a terminating `"`, is a string literal.
A `""` pair is used to escape a single `"`.

Carriage returns in a string literals are ignored, to not force line ending to
be either CRLF or LF.
If you want a string with a carriage return character, construct it manually.

#figure(caption: [String literal example])[
  ```troopl
  "This is a string literal"
  ```
]

== Identifiers

An identifier is any sequence of non-special and non-whitespace characters.
TrOOPL has identifiers of two kinds: variable names and method names.

Variable names are identifiers that start with an uppercase letter.

Numeric literals are identifiers that start with a digit (Not all such
identifiers are valid numbers, however).

Method names are identifiers that start with anything other than a digit or an
uppercase letter.

#figure(caption: [Identifiers example])[
  ```troopl
  Variable-Name
  123.5-
  method-name
  ```
]

=== Numeric literals <numeric-literals>

Not every identifier starting with a digit is a valid numeric literal.
A valid numeric literal either:
- Consists of only digits, with a single optional `.` anywhere except as first
  character, and then an optional `-` at the end.

  The `.` is a decimal point.

  The `-` at the end means the number is negative.
  The reason it goes at the end and not at the beginning is for consistency with
  the method call syntax for negation;
- Is exactly `0nan`, which represents NaN, if the internal numeric
  representation used for numbers supports NaN values (Error otherwise);
- Is exactly `0inf` or `0inf-`, which represent positive and negative infinities
  respectively, if the internal numeric representation used for numbers supports
  infinities (Error otherwise).

== Punctuation

`(`, `)`, `[`, `]`, `{`, and `}` are all their own individual tokens.

== Whitespace

Whitespace between tokens is ignored during parsing.

== Tokenization rules

The precise rules for tokenization of TrOOPL are defined using these greedy
regular expressions:

#figure(caption: [Tokenization rules])[
  ```
  <variable>   ::= [\p{Lu}\p{Lt}][^\(\)\[\]\{\}"# \t\r\n]*
  <number>     ::= [0-9][^\(\)\[\]\{\}"# \t\r\n]*
  <method>     ::= [^0-9\p{Lu}\p{Lt}\(\)\[\]\{\}"# \t\r\n][^\(\)\[\]\{\}"# \t\r\n]*
  <string>     ::= "([^"]|"")*"
  <comment>    ::= #[^\n]*
  <whitespace> ::= [ \t\r\n]+
  ```
]

Unicode version is left unspecified.

#pagebreak()

= Grammar

This section describes the concrete syntax of TrOOPL.

== Programs

A TrOOPL program is a sequence of statements. For example, see
@sequence-of-statements.

== Sequences of statements

A sequence of statements consists of a sequence of non-terminating statements,
followed by a terminating statement, or it is a call chain on the environment
object.

#figure(caption: [Examples of a sequences of statements])[
  ```troopl
  A 1
  B 2
  A + B
  ```

  ```troopl
  io print "Hello World"
  ```

  ```troopl
  # empty sequence evaluates to current environment
  ```
] <sequence-of-statements>

== Non-terminating statements

A non-terminating statement is either a variable definition, or an arbitrary
value (But not a variable, as that would make variable definitions ambiguous).

#figure(caption: [Examples of non-terminating statements])[
  ```troopl
  Var-A Value
  ```

  ```troopl
  Var-B (1 + 1)
  ```

  ```troopl
  (Logger log "Hello")
  ```
]

== Terminating statements

A terminating statement is either a variable definition, or a method call chain.

#figure(caption: [Examples of terminating statements])[
  ```troopl
  Var Value
  ```

  ```troopl
  1 + 1 = 2 then-else "Yes" "No"
  ```
]

== Definitions

A variable definition is either a recursive definition, or a non-recursive
definition.
For examples, see @recursive-definitions and @non-recursive-definitions.

== Recursive definitions

A recursive definition consists of a variable name, followed by an object-like
value.

#figure(caption: [Examples of recursive definitions])[
  ```troopl
  Inf-Recur [Inf-Recur run]
  ```

  ```troopl
  Var {self (Var)}
  ```
] <recursive-definitions>

== Non-recursive definitions

A non-recursive definition consists of a variable name, followed by
non-object-like value.

#figure(caption: [Examples of non-recursive definitions])[
  ```troopl
  Var-A (Var-A + 1) # creates a new Var-A from old Var-A
  ```

  ```troopl
  Var-B "string"
  ```

  ```troopl
  Var-C Var-C # no-op
  ```
] <non-recursive-definitions>

== Object-like values

An object-like value is either an object, or a block.

#figure(caption: [Examples of object-like values])[
  ```troopl
  {method "value"}
  ```

  ```troopl
  [1 + 1]
  ```
] <object-like>

== Non-object-like values

A non-object-like value is a variable, a numeric literal, a string literal, or a
parenthesized statement list.

#figure(caption: [Examples of non-object-like values])[
  ```troopl
  Variable
  ```

  ```troopl
  123.5-
  ```
  
  ```troopl
  "string"
  ```

  ```troopl
  (1 + 1)
  ```

  ```troopl
  ()
  ```
] <non-object-like>

== Values

A value is either an object-like or a non-object-like value.
For examples, see @object-like and @non-object-like.

== Objects

An object is a sequence of object entries surrounded by curly braces.

#figure(caption: [Example of an object])[
  ```troopl
  {Super-Object method-a A B (A + B) method-b "" (Object get-super-object)}
  ```
]

== Object entries

An object entry is either a method definition, or an included value.

#figure(caption: [Examples of object entries])[
  ```troopl
  Super-Object
  ```

  ```troopl
  (Object get-super-object)
  ```

  ```troopl
  method A B (A + B)
  ```
]

== Method definitions

A method definition consists of a method name, followed by a sequence of
variables names (Argument names), terminated by the body, which is a value (But
not a variable, as that could be ambiguously parsed as another argument name).

#figure(caption: [Examples of method definitions])[
  ```troopl
  sum A B (A + B)
  ```

  ```troopl
  get-a (A)
  ```
]

== Blocks

A block consists of a sequence of statements, surrounded by square brackets.

#figure(caption: [Example of a block])[
  ```troopl
  [
    A 1
    B 2
    A + B
  ]
  ```
]

== Method call chains <method-call-chains>

A single method call consists of a value, followed by a method name, followed by
the arguments (A value list).
A method call chain is formed by chaining method calls, left-associatively (With
possibly zero calls, in which case it's just a value).

#figure(caption: [Examples of method call chains])[
  ```troopl
  Object method-a method-b Argument-A method-c (1 + 1) Argument-C
  ```

  ```troopl
  Value
  ```
]

== Environment call chains

When a sequence of statements starts with a method, it's an environment call
chain.
The syntax is similar to @method-call-chains, with the only difference being
that there is no starting value at the start.

#figure(caption: [Examples of environment call chains])[
  ```troopl
  io print "Hello World"
  ```

  ```troopl
  # empty chain, returns environment itself
  ```
]

== Full grammar

The full grammar can be described as the following token-level Backus-Naur form:

#figure(caption: [Full BNF grammar])[
  ```bnf
  <program>                     ::= <full-statements>
  <full-statements>             ::= <statements> | <env-call>
  <statements>                  ::= <non-terminating-statement> <statements>
                                  | <terminating-statement>
  <non-terminating-statement>   ::= <definition> | <value-except-variable>
  <terminating-statement>       ::= <definition> | <call>
  <definition>                  ::= <recursive-definition>
                                  | <non-recursive-definition>
  <recursive-definition>        ::= <variable> <object-like>
  <non-recursive-definition>    ::= <variable> <non-object-like>
  <object-like>                 ::= <object> | <block>
  <non-object-like>             ::= <variable> | <not-object-like-or-variable>
  <not-object-like-or-variable> ::= <number> | <string> | "(" <full-statements> ")"
  <value>                       ::= <object-like> | <non-object-like>
  <value-except-variable>       ::= <object-like> | <not-object-like-or-variable>
  <object>                      ::= "{" <object-entries> "}"
  <object-entries>              ::= "" | <object-entries> <object-entry>
  <object-entry>                ::= <method-definition> | <value>
  <method-definition>           ::= <method> <arguments> <value-except-variable>
  <arguments>                   ::= "" | <arguments> <variable>
  <block>                       ::= "[" <full-statements> "]"
  <call>                        ::= <value> | <call> <method> <values>
  <values>                      ::= "" | <values> <value>
  <env-call>                    ::= "" | <env-call> <method> <values>
  ```
]

#pagebreak()

= Abstract syntax

This section describes the abstract syntax of TrOOPL.

== Expressions

Expression can be represented as the following data structure (Using
Haskell-like syntax):

#figure(caption: [Definition of an expression])[
  ```haskell
  data Expression =
      Definition {name :: String, value :: Expression, scope :: Expression}
    | RecursiveDefinition {
        name    :: String,
        entries :: List ObjectEntry,
        scope   :: Expression}
    | Sequence {first :: Expression, second :: Expression}
    | Object {entries :: List ObjectEntry}
    | Variable {name :: String}
    | NumericLiteral {value :: Number}
    | StringLiteral {value :: String}
    | Environment
    | Call {
        object    :: Expression,
        method    :: String,
        arguments :: List Expression}
  ```
]

For instance, the concrete syntax:

#align(center)[
  ```troopl
  A (0 1 + 2)
  B {self B}
  B ({A ignore-x-and-return-b X B})
  [custom-print ("Hello" + " " + "World")]
  ```
]

... corresponds to the following abstract syntax:

#figure(caption: [Example of an abstract syntax tree])[
  ```haskell
  Definition {
    name  = "A",
    value = Sequence {
      first  = NumericLiteral {value = 0},
      second = Call {
        object    = NumericLiteral {value = 1},
        method    = "+",
        arguments = [NumericLiteral {value = 2}]}},
    scope = RecursiveDefinition {
      name    = "B",
      entries = [MethodDefinition {
        name      = "self",
        arguments = [],
        body      = Variable {name = "B"}}],
      scope   = Definition {
        name  = "B",
        value = Object {entries = [
          Inclusion {value = Variable {name = "A"}},
          MethodDefinition {
            name      = "ignore-x-and-return-b",
            arguments = ["X"],
            body      = Variable {name = "B"}}]},
        scope = Object {entries = [MethodDefinition {
          name      = "run",
          arguments = [],
          body      = Call {
            object    = Environment,
            method    = "custom-print",
            arguments = [Call {
              object    = Call {
                object    = StringLiteral {value = "Hello"},
                method    = "+",
                arguments = [StringLiteral {value = " "}]},
              method    = "+",
              arguments = [StringLiteral {value = "World"}]}]}}]}}}}
  ```
] <abstract-syntax-tree>

== Object entries

Object entries can be represented as the following data structure:

#figure(caption: [Definition of an object entry])[
  ```haskell
  data ObjectEntry =
      MethodDefinition {
        name      :: String,
        arguments :: List String,
        body      :: Expression}
    | Inclusion {value :: Expression}
  ```
]

For examples of object entries, refer to @abstract-syntax-tree.

== Blocks

A block `[...]` is syntactic sugar for an object `{run (...)}`.

For an example of desugared abstract syntax tree representation of a block, see
@abstract-syntax-tree.

== Terminating definitions

A variable definition `Var Value` in the terminating position of a sequence of
statements is equivalent to `Var Value Var`.

Therefore, it gets transformed into the abstract syntax tree as follows:

- If the definition is a non-recursive one, then it results in the following
  structure:

  #align(center)[
    ```haskell
    Definition {
      name  = name,
      value = value,
      scope = Variable {name = name}}
    ```
  ]
- If the definition is a recursive one, then it results in the following
  structure:

  #align(center)[
    ```haskell
    RecursiveDefinition {
      name    = name,
      entries = entries,
      scope   = Variable {name = name}}
    ```
  ]

#pagebreak()

= Static semantics

This section describes the static semantics of TrOOPL.

== Scope

TrOOPL uses lexical scoping for variables.

A definition:

#align(center)[
  ```haskell
  Definition {name :: String, value :: Expression, scope :: Expression}
  ```
]

... brings the variable binding named `name` into the scope of the expression
`scope`, shadowing any existing bindings of the same name.

A recursive definition:

#align(center)[
  ```haskell
  RecursiveDefinition {
    name    :: String,
    entries :: List ObjectEntry,
    scope   :: Expression}
  ```
]

... in addition to bringing the variable binding into the scope of the
expression `scope`, also brings it to the scope of expressions in `entries`.

If the program references variables that were not explicitly bound, a
compile-time error is issued.

#pagebreak()

= Dynamic semantics

This section describes the runtime behavior of a valid TrOOPL program.

== Definitions

A definition:

#align(center)[
  ```haskell
  Definition {name :: String, value :: Expression, scope :: Expression}
  ```
]

... when evaluated:

+ Evaluates `value`;
+ Puts its result into the variable slot corresponding to the new variable named
  `name`;
+ Evaluates the expression `scope` and returns its result.

== Recursive definitions

A recursive definition:

#align(center)[
  ```haskell
  RecursiveDefinition {
    name    :: String,
    entries :: List ObjectEntry,
    scope   :: Expression}
  ```
]

... when evaluated:

+ Creates an empty object, marks it as uninitialized, and puts it into the
  variable slot corresponding to the new variable named `name`;
+ Iterates through each object entry, and for each one:
  - If it's a method definition, adds it to the object being constructed,
    replacing a method with same combination of name + arity if such method
    already exists;
  - If it's object inclusion, evaluates the included expression, and adds all of
    the methods of the resulting object to the one being constructed, replacing
    methods with name + arity combinations that were already there. Also, if the
    included object has internal numeric representation, adds that numeric
    representation to the constructed object, or replaces it if the constructed
    object already has one;
+ Marks the object as initialized;
+ Evaluates the expression `scope` and returns its result.

== Sequences

A sequence:

#align(center)[
  ```haskell
  Sequence {first :: Expression, second :: Expression}
  ```
]

... when evaluated, first evaluates `first`, then evaluates `second` and returns
its result.

== Object expressions

An object expression:

#align(center)[
  ```haskell
  Object {entries :: List ObjectEntry}
  ```
]

... when evaluated:

+ Creates an empty object and marks it as uninitialized;
+ Iterates through each object entry, and for each one:
  - If it's a method definition, adds it to the object being constructed,
    replacing a method with same combination of name + arity if such method
    already exists;
  - If it's object inclusion, evaluates the included expression, and adds all of
    the methods of the resulting object to the one being constructed, replacing
    methods with name + arity combinations that were already there. Also, if the
    included object has internal numeric representation, adds that numeric
    representation to the constructed object, or replaces it if the constructed
    object already has one.
    Trying to include an uninitialized object will result in an error;
+ Marks the object as initialized and returns it as the result.

A method with duplicate argument names is not valid TrOOPL, and behavior in such
case is left unspecified.
Interpreters may choose to catch that during a preprocessing step and error, or
shadow an earlier argument, depending on what they find easier.

== Variables

A variable expression:

#align(center)[
  ```haskell
  Variable {name :: String}
  ```
]

... when evaluated, returns the object stored at the slot corresponding to the
variable named `name` in the current scope.

== Numbers

A numeric literal expression:

#align(center)[
  ```haskell
  NumericLiteral {value :: Number}
  ```
]

... when evaluated, returns a number object as described in @numbers, that
represents the number `value`.

== String literals

A string literal expression:

#align(center)[
  ```haskell
  StringLiteral {value :: String}
  ```
]

... when evaluated, returns a string object as described in @strings, that
represents the string `value`.

== Environments

An environment expression:

#align(center)[
  ```haskell
  Environment
  ```
]

... when evaluated, returns the current dynamic environment. See @environment

== Method calls

A method call:

#align(center)[
  ```haskell
  Call {object :: Expression, method :: String, arguments :: List Expression}
  ```
]

... when evaluated:

+ Evaluates the expression `object`, if the returned object is marked as
  uninitialized, aborts and finishes the program with failure;
+ Evaluates each expression in `arguments` list, from left to right;
+ Calls the method named `method` on the object returned by the expression
  `object`, with objects returned from expressions from `arguments` list as the
  arguments, and returns the result of that method call, aborting and finishing
  the program with failure if the object doesn't have a method of such name +
  arity.

== Tail call optimization

An expression is in tail call position if either:

- It's the whole body of a method;
- It's the `scope` field of a `Definition` expression that is in tail call
  position;
- It's the `second` field of a `Sequence` expression that is in tail call
  position.

A `Call` expression in tail call position is guaranteed to reuse the stack frame
of the method it is located in, allowing to encode arbitrarily long loops using
recursion.
Without this optimization, trying to do so might result in a stack overflow.

== Objects

Every value in TrOOPL is an object.
An object is a set of methods, where each method is just a closure.
Objects are passed by reference.

Unlike in other object-oriented languages, methods in TrOOPL don't
accept an implicit "self" argument.
Instead, you are expected to use recursive definitions to achieve the same
functionality.

== Errors

When an error occurs, program terminates with no ability to recover. Recoverable
errors are encoded with values.

When reporting an error, the interpreter gets the filename from the AST node
that caused the error.
The filename is stored in the node during parsing, from the result of `filename`
call on the current environment (Called once per each `eval`. No need to call at
program start, since default `filename` is guaranteed to not have side effects,
so the call is not observable).
If that call produced an invalid string or did not exist, an
implementation-defined default is used.

#pagebreak()

= Builtins

This section lists what builtins are available to a TrOOPL program, as well as
describes their interfaces.

Builtins are objects that are either produced or expected by builtin methods, or
provided by the interpreter directly.

== Booleans

TrOOPL provides two default environment methods for booleans: `true` and
`false`, returning boolean objects representing true and false values,
respectively.

A boolean is an object with a method `then-else X Y`, which returns `X` if the
boolean object represents a true value, and `Y` if the boolean object represents
a false value.

Standard boolean operations such as `and`, `or`, and `not` can all be
implemented in terms of `then-else`.

Builtin methods that consume booleans as their arguments do not use any
internal representation or method of the argument other than the `then-else`
method.

When a boolean is constructed by the interpreter (Or by `true` or `false`
methods), it is not what the user actually receives.
The minimal boolean is first passed into `core extend boolean` as its only
argument, with result of that function being returned to the user.

== Numbers <numbers>

The interpreter creates numbers whenever it evaluates a numeric literal.

When the interpreter creates a number, it creates an object with some internal
numeric representation (The exact representation is unspecified, but the
prototype uses OCaml's `float` type) so that methods that consume numbers as
arguments can access the value those object represent, not only their interface.

This representation is not visible to the programmer directly, and only affects
the behavior of builtin methods that accept numbers.

When a builtin expecting a number is called with an object that does not have
such internal numeric representation attached, the program terminates with a
failure.

Builtin methods consuming numbers as arguments do not depend on the object's
methods, and only care about the internal numeric representation.

In addition to the internal numeric representation, numbers have following
methods (The number object the methods are called on is referred to as `Self`):

- `+ X` --- produces a new number object that represents the sum of numbers
  represented by `Self` and `X`;
- `- X` --- produces a new number object that represents the difference of
  numbers represented by `Self` and `X`;
- `-` --- produces a new number object that represents the negation of the
  number represented by `Self`;
- `* X` --- produces a new number object that represents the product of numbers
  represented by `Self` and `X`;
- `/ X` --- produces a new number object that represents the result of division
  of the number represented by `Self`, by the number represented by `X`.
  Result of division by 0 is unspecified;
- `mod X` --- produces a new number object that represents the remainder of
  flooring division of the number represented by `Self`, by the number
  represented by `X`. The result on division by 0 is unspecified;
- `rem X` --- produces a new number object that represents the remainder of
  truncating division of the number represented by `Self`, by the number
  represented by `X`.
  The result on division by 0 is unspecified;
- `^ X` --- produces a new number object that represents the result of
  exponentiation of the number represented by `Self`, to the power of the
  number represented by `X`. Raising negative numbers to integer powers must
  work without failures.
  The result of raising negative numbers to non-integer power is unspecified;
- `log X` --- produces a new number object that represents logarithm base `X` of
  `Self`.
  The result for non-positive `Self` or `X`, as well as `X = 1` is unspecified;
- `= X` --- produces a boolean object that shows whether the number represented
  by `Self` is equal to the number represented by `X`;
- `<> X` --- produces a boolean object that shows whether the number represented
  by `Self` is not equal to the number represented by `X`;
- `< X` --- produces a boolean object that shows whether the number represented
  by `Self` is strictly less than the number represented by `X`;
- `> X` --- produces a boolean object that shows whether the number represented
  by `Self` is strictly greater than the number represented by `X`;
- `<= X` --- produces a boolean object that shows whether the number represented
  by `Self` is less than or equal to the number represented by `X`;
- `>= X` --- produces a boolean object that shows whether the number represented
  by `Self` is greater than or equal to the number represented by `X`;
- `floor` --- produces a new number object that represents the number
  represented by `Self` rounded down;
- `ceil` --- produces a new number object that represents the number represented
  by `Self` rounded up;
- `trunc` --- produces a new number object that represents the number
  represented by `Self` rounded towards zero;
- `positive?` - returns true if the number positive, false otherwise (Negative
  zero counts as negative);
- `to-string` --- produces a string object containing the decimal
  representation of the number represented by `Self`. The precision of the
  decimal representation is unspecified, but the method must produce a string
  that counts as a numeric literal according to @numeric-literals, if possible.
  If the number is an integer, there must be no decimal point in the
  representation.
  If a number is not representable this way, the representation is unspecified.

If NaN and/or infinities are supported, they extend the domain of the numeric
operations above the same way IEEE 754 floating point numbers would. `X log Y`
is equivalent to `X ln / (Y ln)` where `ln` is IEEE 754 natural logarithm.

If internal representation distinguishes positive and negative zeros, the
methods must behave accordingly.
Notably, the sign is to be taken into account in negation, multiplication,
division, and `to-string`.
Comparisons must treat positive and negative zeros as equal.

When a number is constructed by the interpreter, instead of being immediately
returned to the user, it first gets passed into `core extend number` as its only
argument, with the result of that call being returned to the user.

== Strings <strings>

The interpreter creates string objects whenever it evaluates a string literal.
It immediately constructs the number objects for each index from left to right,
then constructs number object representing length.

A string is an object with following methods:

- `at X` --- returns the character of the string at index `X` (Zero-indexed) as
  a positive number object representing the Unicode code point, or a negative
  number representing an arbitrary byte (Byte with value $B$ maps to $-B$).
  Default implementation returns the exact same number object every time you
  call this method with the same index;
- `size` --- returns the size of the string in Unicode code points.
  Default implementation returns the exact same number object every time you
  call this method.

Builtin methods that consume strings as their arguments do not use any
internal representation or methods of the argument other than those two methods.

When a string is constructed by the interpreter, instead of being immediately
returned to the user, it first gets passed into `core extend string` as its only
argument, with the result of that call being returned to the user.

== Lists

Lists are constructed and consumed by some of the methods from the default
environment.
If has the following methods:

- `at X` --- returns element at index `X` (Zero-indexed);
- `size` --- returns the size of the list.

Builtin methods that produce lists materialize the lists ahead of time (Unless
specified otherwise), so call to both of the above methods return same instances
given you call them with same arguments.
This is not a general requirement for user-created lists.

As you may have noticed, strings are a subset of lists, and therefore can be
passed to functions expecting minimal lists.

When default environment's methods (Except for `core from-seq`) create lists,
they are not returned directly, but passed into `core extend list`, result of
which is then returned.

== Sequences

Sequences are not produced by the interpreter or default environment's methods,
but are consumed by `core from-seq`.
Sequences represent delayed linked lists, and work similar to OCaml's sequences.
A sequence has just one method:

- `run` --- computes the sequence node.

A sequence node has the following methods:

- `cons?` --- returns a boolean. if true, the node also has the following two
  methods, if false, it represents a NIL value and therefore does not have those
  methods;
- `get` --- gets value stored in this sequence node;
- `next` --- gets the next sequence in the chain.

== Errors <errors>

Recoverable errors are returned as values.
They are extensions of other types, with extra `ok?` method attached, returning
a boolean.

If `ok?` returns true, the rest of the method set is that of a normal type.

If `ok?` returns false, the rest of the method set does not contain methods of
the extended type, but rather error information.
For custom errors, programmer is free to choose any kinds of methods for that,
but default environment uses `message` method, returning a string with
description of the error.

When the default environment's methods create recoverable errors, they are not
returned directly, but passed into `core extend error`, result of which is then
returned.
Recoverable errors constructed by the interpreter also eagerly construct the
values returned by `ok?` and `message` once, eagerly, which are then returned on
every call to those methods, instead of constructing new ones every time.

== Environment <environment>

TrOOPL provides a special builtin value called the environment. An environment
is what by default contains all of the machinery required to introduce impure
computations into the language, such as creating mutable state, I/O, and file
system access.

Unlike variables, environment is dynamically scoped, meaning instead of
inheriting the environment of surrounding lexical scope, environment is
inherited from the caller of the method currently being evaluated.

When the program starts, the environment has the following interface:

```troopl
Default-Environment {
  io { # let's call this `io`
    print     X (...) # X: string -> io? = print X, with newline, return `io`
    raw-print X (...) # X: string -> io? = print X, without newline/flush, return `io`
    write     X (...) # X: list -> io? = write bytes X to stdout, return `io`
    read-line   (...) # -> string?{message,eof?} = read one line from stdin, with LF stripped
                      # `eof?` is true if couldn't read due to EOF
    read      N (...) # N: int -> list? = read at most N bytes (N > 0). If empty, it's EOF
    flush       (...) # -> io? = flush stdout
    error { # let's call this `err`
      print     X (...) # X: string -> err? = print X to stderr, with newline, return `err`
      raw-print X (...) # X: string -> err? = print X to stderr, without newline/flush, return `err`
      write     X (...) # X: list -> err? = write bytes X to stderr, return `err`
      flush       (...) # -> err? = flush stderr
    }
  }
  fs { # let's call this `fs`
    read  F   (...) # F: string -> string? = read whole file F as string (no CRLF normalization)
    write F S (...) # F: string, S: string -> fs? = write string in S to file F, return `fs`
    open-read F { # F: string -> read-file? = opens file F for reading
      read N (...) # N: int -> list? = read at most N bytes (N > 0). If empty, it's EOF
                   # crash if file was closed
      close  (...) # -> {}? = close file, return empty object on success, does not crash
                   #          attempt to close a closed file results in a recoverable error
    }
    open-write F { # F: string -> write-file? = opens file F for writing
      write X (...) # X: list -> write-file? = write bytes X to file, return self, crash if closed
      flush   (...) # -> write-file? = flush the buffer associates with the file, crash if closed
      close   (...) # -> {}? = close file, return empty object on success, does not crash
                    #          attempt to close a closed file results in a recoverable error
    }
    metadata F { # F: string -> metadata? = return metadata for file at path F (stat)
                 # values are constructed at the time of call to `metadata`, not recreated each call
      exists?  (...) # -> bool = true if file exists
      file?    (...) # -> bool = true if file exists and is a normal file
      dir?     (...) # -> bool = true if file exists and is a directory
      other?   (...) # -> bool = true if file exists and is of any other type than above
      accessed (...) # -> num = access time as Unix timestamp (0 if file doesn't exit)
      modified (...) # -> num = modification time as Unix timestamp (0 if file doesn't exit)
      size     (...) # -> int = total file size in bytes (0 if file doesn't exit)
    }
    real-path   F (...) # F: string -> string? = absolute path to F, without ./.. and symlinks
    rename   F F' (...) # F: string, F': string -> fs? = rename file F to F'
    make-dir    D (...) # D: string -> fs? = create directory named D
    remove      F (...) # F: string -> fs? = remove file F
    remove-dir  D (...) # D: string -> fs? = remove empty directory D
    list-dir    D (...) # D: string -> list? = list files in a directory (list of strings)
                        # excludes . and ..
    working-dir   (...) # -> string? = return current working directory
    working-dir D (...) # D: string -> fs? = set current working directory
    separator     (...) # -> int = path separator character, creates new one every call
  }
```
```troopl
  system {
    args (...) # -> list = list of strings, command line arguments, creates new list every call
               # first element is name of the entry point file
    run C (...) # C: list -> command-result? = equivalent to `system run C ""`
                # does not actually construct the empty string
    run C I { # C: list, I: string -> command-result? = run command C with I as stdin
              #                                         crash on empty list
      stdout    (...) # -> string = captured stdout
      stderr    (...) # -> string = captured stderr
      exit-code (...) # -> int = exit code (-N for signal N)
    }
    time (...) # -> num? = Unix timestamp, at least 1 second precision (can be subsecond)
    exit N (...) # N: int -> never = terminate the program with exit code N
  }
  utf-8 {
    to-bytes   X (...) # X: string -> list = convert string X to byte list, with negatives
    from-bytes X (...) # X: list -> string = convert byte list X to string, with negatives
  }
  env {
    run  E B (...) # E: any, B: block -> type of (B run) = run B in environment E
    bind E O (...) # E: any, O: any -> type of O = wrap all methods of O in `run E [...]`
                   #                               retains the numeric tag
  }
  eval S (...) # S: string -> any = evaluate string S as TrOOPL code
               #                    uses current environment, fresh lexical scope
  box X {        # X: any -> box = return new box with X as content
    set X' (...) # X': any -> box = set box content to X', return self
    get    (...) # -> any = return box contents
  }
  array { # -> array = return new mutable array
    set I X (...) # I: int, X: any -> array = set value at index I to X, return self
    at  I   (...) # I: int -> any = return value at index I
    push X  (...) # X: any -> array = add X to end of array, return self
    pop     (...) # -> any = remove last element of array and return it
    size    (...) # -> int = return current size (constructs new number every time)
  }
  true  (core extend boolean {then-else A B (A)})
  false (core extend boolean {then-else A B (B)})
  core {
    extend {
      boolean B (B) # B: bool -> new-bool (called whenever new boolean is created)
      number  N (N) # N: num -> new-num (called whenever a new number is created)
      string  S (S) # S: string -> new-string (called whenever a new string is created)
      list    L (L) # L: list -> new-list (called whenever a new list is created)
      error   E (E) # E: a?b -> new-(a?b) (called whenever a new recoverable error is created)
    }
    tag N (...) # N: num -> num-minimal = return an object with no methods but same numeric tag
                # returns an object with no numeric tag if N doesn't have one
    from-tag N (...) # N: num-minimal -> num = N filled with numeric methods according to the tag
                     # does not call `core extend number`
    from-seq S (...) # S: seq -> list = return a new list with values from S
                     # does not call `core extend list`, the resulting object is just {at,size}
  }
  filename (...) # -> string = name of the current file, used for error reporting
  crash S (...) # S: string -> never = terminate the program with error message S
}
```

... where `<type>?<error>` corresponds to an error type (See @errors), extending
`<type>` on success, and having methods of `<error>` on error.
Omitted `<error>` implies that it is `{message}`, where `message` is a method
returning a string, which is the description of the error.

Wherever a string is expected according to the types, but system doesn't
guarantee UTF-8 results (Such as stdout, stderr, filenames, file contents),
invalid bytes are left in as negative numbers (Since invalid bytes can only be
in range [128; 255], that means such values will only be in range [-255; -128]).
Likewise, any system operation that expects a string, when converting it to
bytes, must take these negative numbers into account (The whole [-255;-1]
range).
This keeps string operations convenient, while still allowing to work on raw
bytes if needed.

#pagebreak()

= Change log

== Version 0.1

The first named version

== Version 0.2

- `core from-seq` no longer calls `core extend list`.
  This is done to allow copying strings (And potentially other list-like
  structures) using the same builtin functionality, without performing
  unnecessary computation or polluting objects with unwanted method of custom
  list extensions. `core from-seq` is a pretty low-level operation anyway, so
  having to manually call `core extend list` shouldn't be a usability issue;
- Added numeric literals for NaN and infinities.
  Having those would be convenient, plus it standardizes the formatting of such
  numbers by `to-string`;
- Specified behavior for negative zeros;
- Removed `utf-8 to-string` and `utf-8 from-string`.
  They are not needed that much now that there exist `utf-8 to-bytes` and `utf-8
  from-bytes`, and if you still want them, are very easy to implement in terms
  of the conversion methods that still remain;
- Added `write` in `io` and `io error`, for compatibility with output file
  handle interface;
- Added `flush` to output file handles;
- Added `read N` to `io` for compatibility with input file handle interface;
- Added `eof?` method to the error variant of the result of `io read-line` to
  signal if the read files due to EOF;
- Added `args` to `system` for command-line arguments;
- Specified when objects are created by `fs metadata`;
- Specified the error code for signal termination in `system run`;
- Specified that operations on closed files crash.

== Version 0.3

- Added `log X` to numbers;
- Added `separator` to `fs` in the environment;
- Changed `filename` behavior --- now gets called at the time of parsing instead
  of when an error occurs;
- Added `from-tag N` to `core`;
- Made `system time` fallible, as well as specified its precision;
- Specified `core tag N` behavior for non-numeric `N`;
- Specified `to-string` behavior for integers;
- Changed `mod N` to mean remainder from flooring division instead of Euclidean
  division;
- Added `error` to `core extend`;
- Specified that `fs list-dir D` excludes `.` and `..`;
- Added `positive?` to numbers. This is important when negative zeroes are
  supported - before that, there was no ergonomic way of retrieving the sign bit
  of negative zero;
- Now explicitly says that Unicode version is unspecified;
- Specified behavior for `system run` with empty lists;
- Specified that `env bind` retains the numeric tag;
- Specified that recoverable errors constructed by the interpreter have eagerly
  constructed values;
- Specified that duplicate arguments are invalid;
- Specified behavior when closing an already closed file.
