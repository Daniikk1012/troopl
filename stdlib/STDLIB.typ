#set page(numbering: "1")
#set heading(numbering: "1.")

*TrOOPL standard library* \
Version v0.3 \
For TrOOPL v0.3

The standard library is an environment, providing extensions on top of the
default environment.

Since some of the methods of the default environment are modified, descriptions
for the whole interface are provided, even when there is no change from default
TrOOPL environment.

When methods describe the type of the input they expect, behavior on providing
an object that is not of the said type as the argument is unspecified (But in
practice will usually result in a crash).

A lot of methods of the standard library expect the current environment to be
that of the standard library itself.
This is intentional, as it allows you to override and extend its functionality
easily, but it also means that you should be careful when trying to use any
other kind of environment when calling its methods.
No specific guarantees are made for what kind of environments are supported.

#pagebreak()

#outline()

#pagebreak()

= Types

This section describes the interfaces of types used throughout the standard
library.

The types describe the values *produced* by the standard library, not consumed.
For consumption, the standard library works for any object satisfying the
default TrOOPL interfaces --- `then-else A B` for booleans, the default
number interface for numbers (Numeric tag is always not enough), `at Index` and
`size` for strings and lists.

== Boolean <boolean>

Booleans represent two values - true or false, represented by behavior of the
`then-else A B` method, from which the rest of the methods of a boolean are
derived.
It has the following methods (The boolean the methods are attached to is
referenced as `Self`).

=== `then-else A B`

Returns `A` if the boolean represents a true value, `B` otherwise.

=== `and Other`

Returns a new boolean representing the conjunction of `Self` and `Other`.

Specifically, the result is `Self then-else Other Self`.

=== `and-then Block`

Returns a new boolean representing the conjunction of `Self` and result of
block `Block`. `Block` is only evaluated if `Self` is true.

Specifically, the result is `Self then-else Block [Self] run`.

=== `or Other`

Returns a new boolean representing the disjunction of `Self` and `Other`.

Specifically, the result is `Self then-else Self Other`.

=== `or-else Block`

Returns a new boolean representing the disjunction of `Self` and result of
block `Block`. `Block` is only evaluated if `Self` is false.

Specifically, the result is `Self then-else [Self] Block run`.

=== `xor Other`

Returns a new boolean representing the exclusive OR of `Self` and `Other`.

Specifically, the result is
`Self then-else [Other then-else [false] [Self] run] [Other] run`.

=== `-> Other`

Returns a new boolean representing "`Self` implies `Other`".

Specifically, the result is `Self then-else [Other] [true] run`.

=== `not`

Returns a new boolean representing negation of `Self`.

Specifically, the result is `Self then-else [false] [true] run`

=== `then Then-Block`

Starts a [`then`]-[`else-if`]-[`else`/`end`] chain.
Returns an object with following methods.

==== `else Else-Block`

Evaluates `Self then-else Then-Block Else-Block run`.

==== `else-if Condition-Block Else-If-Block`

Creates a new [`then`]-[`else-if`]-[`else`/`end`] chain object equivalent to
`Self then Then-Block` if `Self` is true, and
`Condition-Block run then Else-If-Block` otherwise.

==== `end`

Equivalent to calling `else [{}]` on the [`then`]-[`else-if`]-[`else`/`end`]
chain object.

=== `= Other`

Equivalent to `Self xor Other not`.

=== `<> Other`

Equivalent to `Self xor Other`.

=== `> Other`

Equivalent to `Self -> Other not`.

=== `< Other`

Equivalent to `Other -> Self not`.

=== `>= Other`

Equivalent to `Other -> Self`.

=== `<= Other`

Equivalent to `Self -> Other`.

=== `to-string`

Returns string representation of the boolean.

Specifically, the result is `Self then-else "true" "false"`

== Number <number>

Numbers represent real numeric values, with the actual representation stored in
the object's numeric tag.
In addition to the numeric tag, numbers produced by the standard library have
the following methods (The number to which the methods are attached to is
referred to as `Self`).

=== `+ Other`

Returns a new number representing $#`Self` + #`Other`$.

=== `- Other`

Returns a new number representing $#`Self` - #`Other`$.

=== `-`

Returns a new number representing $-#`Self`$.

=== `* Other`

Returns a new number representing $#`Self` dot #`Other`$.

=== `/ Other`

Returns a new number representing $#`Self` / #`Other`$.

Behavior on $#`Other` = 0$ is in accordance with IEEE 754 if infinities and/or
NaNs are supported, otherwise unspecified.

=== `mod Other`

Returns a new number representing $#`Self` mod #`Other`$ (Remainder of floor
division).

This value (`Result`) is such that `Self // Other * Other + Result = Self`.

Behavior on $#`Other` = 0$ is unspecified.

=== `rem Other`

Returns a new number representing $#`Self` % #`Other`$ (Remainder of
truncating division).

This value (`Result`) is such that `Self / Other trunc * Other + Result = Self`.

Behavior on $#`Other` = 0$ is unspecified.

=== `^ Other`

Returns a new number representing $#`Self` ^ #`Other`$.

Raising negative numbers to integer powers works without failures.
If infinities and/or NaNs are supported, behavior is according to IEEE 754.
Otherwise, behavior for raising negatives to non-integer powers is unspecified.

=== `log Other`

Returns a new number representing $log_#`Other`\(#`Self`)$.

Results for negative `Self` and $#`Other` = 1$ if infinities and/or NaNs are
supported are according to IEEE 754's result of $ln(#`Self`)/ln(#`Other`)$,
otherwise unspecified.

=== `// Other`

Returns a new number representing $floor(#`Self` / #`Other`)$.

Avoids rounding error of first dividing, then rounding, to make sure that
`Self // Other * Other + (Self mod Other) = Self` holds.

Behavior on $#`Other` = 0$ is in accordance with IEEE 754 if infinities and/or
NaNs are supported, otherwise unspecified.

=== `min Other`

Returns a new number representing $min(#`Self`, #`Other`)$.

=== `max Other`

Returns a new number representing $max(#`Self`, #`Other`)$.

=== `= Other`

Returns a new boolean representing comparison $#`Self` = #`Other`$.

=== `<> Other`

Returns a new boolean representing comparison $#`Self` != #`Other`$.

=== `> Other`

Returns a new boolean representing comparison $#`Self` > #`Other`$.

=== `< Other`

Returns a new boolean representing comparison $#`Self` < #`Other`$.

=== `>= Other`

Returns a new boolean representing comparison $#`Self` >= #`Other`$.

=== `<= Other`

Returns a new boolean representing comparison $#`Self` <= #`Other`$.

=== `floor`

Returns a new number representing $floor(#`Self`)$ (Round number towards
negative infinity).

=== `ceil`

Returns a new number representing $ceil(#`Self`)$ (Round number towards positive
infinity).

=== `trunc`

Returns a new number representing $"trunc"(#`Self`)$ (Round number towards
zero).

=== `abs`

Returns a new number representing $abs(#`Self`)$.

=== `inv`

Returns a new number representing $1 / #`Self`$.

=== `sqrt`

Returns a new number representing $sqrt(#`Self`)$.

For negative numbers, returns NaN if supported, otherwise behavior is
unspecified.

=== `positive?`

Returns true if the number is positive, false otherwise.

Returns false for NaN and negative zero, if supported.

=== `to-string`

Returns a new string containing representation of `Self`.
Precision is unspecified.

Produces a valid TrOOPL numeric literal.
If the number is not representable as a TrOOPL numeric literal, the result is
unspecified.
For integers, produces a string without decimal point.

== String <string>

Strings represent sequences of Unicode codepoints, with support for non-Unicode
bytes, which are used verbatim instead of being translated to UTF-8 during
encoding.
During decoding, if invalid UTF-8 bytes are encountered, they are stored in the
string as a non-Unicode byte.
This is done to support lossless conversion between strings and byte lists.

Valid Unicode code points are represented as nonnegative integers, while
a non-Unicode byte $B$ is encoded as $-B$.

Strings produced by standard library have all of the methods from
#link(<list>)[lists] where elements are the code points and non-Unicode bytes,
and methods produce strings instead of lists.
Methods that differ or are not present in lists are described below (The object
the methods are attached to is referred to as `Self`).

=== `to-number`

Parses the string as a TrOOPL number and returns the result.

Returns a #link(<error>)[recoverable error], with message "parse error".

Does not parse NaNs or infinities, and doesn't take negative zeroes into
consideration, even if all of them are supported.

=== `to-bytes`

Equivalent to `utf-8 to-bytes Self`.

=== `to-string`

Returns the string with each '`"`' escaped according to TrOOPL string literal
syntax, and wrapped between '`"`'s.

This does not treat carriage returns specially, despite string literals in
TrOOPL ignoring them, meaning this will result in lossy conversion if the
string contains carriage return characters.

== List <list>

Lists represent sized, indexable sequences of arbitrary elements.

Methods of lists produced by the standard library are described below (The
object to which the methods are attached is referred to as `Self`).

=== `at Index`

Returns the element at index `Index` (number, integer). Lists are 0-indexed.

Crashes on out of bounds access.

=== `size`

Returns the size of the list as a number.

=== `map Function`

Returns a new list where each item `X` of self has been replaced with
`Function run X`.

This results in a lazy list that delegates indexing to `Self` on each call to
`at Index` and `size`.
This also doesn't cache the results of `Function run X`, so it will be
recalculated on every access.
To avoid that, after using this method, call #link(<copy>)[`copy`].

=== `zip Other`

Returns a new list where each element is a pair of corresponding elements from
lists `Self` and `Other`.
This results in a lazy list that delegates indexing to `Self` and `Other` on
each call to `at Index` and `size`.
To avoid that, after using this method, call #link(<copy>)[`copy`].

=== `+ Other`

Returns a new list representing concatenation of lists `Self` and `Other`.
The resulting list's size is the sum of the sizes of the two lists.

This results in a lazy list that delegates indexing to `Self` and `Other` on
each call to `at Index` and `size`.
To avoid that, after using this method, call #link(<copy>)[`copy`].

=== `sub Start End`

Returns a new list that represents a sublist of `Self`, starting at index
`Start` (number, integer, inclusive), and ending at `End` (number, integer,
exclusive).
No bound checks or input validation is done, so this might result in an invalid
list.

This results in a lazy list that delegates indexing to `Self` on each call to
`at Index`.
To avoid that, after using this method, call #link(<copy>)[`copy`].

=== `find-sub-index Sublist`

Returns the index of the first sublist equal to `Sublist` (Via `= Other`).
Returns $(#`Self size`)-(#`Sublist size)+1`$ if not found. Empty `Sublist` is
always found, at index 0.

=== `reverse`

Returns a new list that represents `Self` reversed.

This results in a lazy list that delegates indexing to `Self` on each call to
`at Index` and `size`.
To avoid that, after using this method, call #link(<copy>)[`copy`].

=== `sort`

Returns a new list that represents `Self` sorted.
This method allocates a new underlying list, not merely a proxy object.

Sorting is done by using `<= Other` method on the elements.
The sort is stable.

=== `bisect Predicate`

Returns index where for element `X`, `Predicate run X` is true, or length of the
list if no such element was found, in logarithmic time, assuming the list is
ordered in such a way that `Predicate run X` returns false for all elements
before that index, and true for all elements after it.

=== `= Other` <list-eq>

Returns true if sizes of `Self` and `Other` match and for all elements `X` of
`Self` and corresponding elements `Y` of `Other`, `X = Y` returns true,
otherwise false.
Stops iteration on first non-equal pair of elements.

=== `<> Other`

Negation of #link(<list-eq>)[`Self = Other`].

=== `< Other`

Returns true if `Self` is lexicographically less than `Other`, comparing
elements of `Self` (`X`) to elements of `Other` (`Y`) using `X = Y`, and
`X < Y`, otherwise false.
Stops iteration on first element where `X = Y` returns false, then decides
result of the comparison based on result of  `X < Y`.
A proper prefix of a list is considered to be the lesser one.

=== `> Other`

Returns true if `Self` is lexicographically greater than `Other`, comparing
elements of `Self` (`X`) to elements of `Other` (`Y`) using `X = Y`, and
`X > Y`, otherwise false.
Stops iteration on first element where `X = Y` returns false, then decides
result of the comparison based on result of `X > Y`.
A proper prefix of a list is considered to be the lesser one.

=== `<= Other`

Negation of `Self > Other`.

=== `>= Other`

Negation of `Self < Other`.

=== `copy` <copy>

Returns a new list with same elements as in `Self`, reconstructing it with
`from-seq` to ensure $O(1)$ `at Index` and `size`.

=== `to-seq`

Returns a new #link(<sequence>)[sequence] with elements from the list.

The sequence will be lazy and delegate to the list.
If that's a problem, create a copy of the list before converting it to a
sequence.

=== `to-string`

Returns a new string, which is "`list <>`" if the list is empty, and otherwise
the results of `to-string` of each element joined with "` , `" in between,
wrapped between "`list < `" and "` >`"

== Array <array>

An array represents a mutable growable ordered collection of elements.
Arrays have all of the methods of a #link(<list>)[list].
Those methods behave exactly the same as methods of a list, except that `copy`
returns an array instead of a list (Other list-returning methods still return
lists).
Methods of arrays that are not methods of lists or array-specific changes are
described below.

=== `set Index Value`

Sets the value of element at index `Index` (number, integer) to `Value`.
Crashes if the index is out of bounds.

Returns the array itself.

=== `push Value`

Add `Value` as the last element of the array.

Returns the array itself.

=== `pop`

Removes the last element of the array and returns it.

Crashes if the array is empty.

=== `clear`

Removes all elements from the array.

Returns the array itself.

=== `insert Index Value`

Inserts `Value` at index `Index` (number, integer), shifting values to the right
of it.
Equivalent to `push Value` if `Index` is equal to the size of the array.

Crashes on out of bounds insertion.

Returns the array itself.

=== `remove Index`

Removes value at index `Index` (number, integer), shifting values on the right
of it 1 element to the left.

Crashes on out of bounds removal.

Returns the removed element.

=== `append Other`

Appends all of the elements of the list `Other` to the end of the array.

Returns the array itself.

=== `reverse-in-place`

Reverses the array in-place.

Returns the array itself.

=== `sort-in-place`

Sorts the array in-place.

Returns the array itself.

== Sequence <sequence>

A sequence represents a lazy, potentially infinite sequence of values organized
in a way similar to singly-linked lists.
Elements are not computed until iteration.
While generally it is not guaranteed whether querying elements from the same
sequence multiple times results in caching, recalculating said elements, or even
side effects, following methods produce sequences that recalculate their
results every time, and for one full consumption of the resulting sequence
consume the input sequences from which the result was constructed at most once.

A sequence that has a standard method `<method>` is expected to have its cons
node's `next` to return a sequence that also has said method. So, if a sequence
has `map Function`, it expects each `next` call to also result in a sequence
with `map Function`.

Sequences have the following methods (The object they are attached to is
referred to as `Self`).

=== `run`

Computes and returns the current sequence node.
The sequence node has the following methods.

==== `cons?`

Returns true if this node is a cons node, false otherwise.

==== `get`

Only exists if the sequence node is a cons node.

Returns the value stored in this sequence node.

==== `next`

Only exists if the sequence node is a cons node.

Returns the next sequence item.

=== `map Function`

Constructs a new lazy sequence where for each element `X` in `Self` the element
would be `Function run X`.

=== `filter Predicate`

Constructs a new lazy sequence where for each element `X` in `Self` the element
is only included if `Predicate run X` is true.

=== `zip Other`

Constructs a new lazy sequence where elements are #link(<pair>)[ordered pairs]
of the corresponding elements in `Self` and `Other`.
The resulting sequence ends when either `Self` or `Other` ends.

Check order is `Self` then `Other`, so if while computing the next element it
turns out that `Self` reached the end, no attempt to compute the next element of
`Other` will be made.

=== `+ Other`

Returns a new lazy sequence consisting of all items in `Self` followed by items
in `Other`.

=== `take Number`

Returns a new lazy sequence with same elements as in `Self`, but limited to at
most `Number` of elements.

Negative `Number` results in no elements being taken.

=== `drop Number`

Returns a new lazy sequence with same elements as in `Self`, but with first
`Number` of elements dropped.
If the sequence had less items than `Number`, the resulting sequence is empty.

Negative `Number` results in no elements being dropped.

=== `take-while Predicate`

Returns a new lazy sequence with same elements as in `Self`, but only taking
elements until `Predicate run X` (Where `X` is the element being tested) returns
false.

=== `drop-while Predicate`

Returns a new lazy sequence with same elements as in `Self`, but dropping
elements until `Predicate run X` (Where `X` is the element being tested) returns
false.

=== `find-index Predicate`

Returns the 0-based index of the first element `X` for which `Predicate run X`
is true as a number, or size of the sequence if no such element was found.

=== `intersperse Value`

Puts `Value` in between each pair of consecutive elements of the sequence.
Does nothing to sequences of size 0 and 1.

=== `left-fold Default Function`

Performs a left fold over the sequence, repeatedly calculating
`Function run Accumulator Value`, where `Accumulator` is the result of the
previous call to `Function run Accumulator Value` (`Default` at the start), and
`Value` is the current sequence element.

The result is the result of the last call of `Function run Accumulator Value`.

=== `right-fold Default Function`

Performs a right fold over the sequence, repeatedly calculating
`Function run Value Accumulator-Block`, where `Accumulator-Block` is a block
that calculates the result of the next call to
`Function run Value Accumulator-Block` (`Default` when sequence has reached its
end), and `Value` is the current sequence element.

This method might result in a stack overflow for sequences that are too long as
it is not tail recursive.

The iteration only progresses if `run` is called on `Accumulator-Block`,
allowing the fold to short-circuit.

The result is the result of the first call of
`Function run Value Accumulator-Block`.

=== `left-scan Default Function`

Performs a left scan over the sequence, repeatedly calculating
`Function run Accumulator Value`, where `Accumulator` is the result of the
previous call to `Function run Accumulator Value` (`Default` at the start), and
`Value` is the current sequence element.

The result is a lazy sequence where first element is `Default` and each element
after that is the result of the corresponding
`Function run Accumulator Value` call.
This means that the resulting sequence will have 1 more element than `Self`.

=== `flatten`

Returns a new lazy sequence removing one layer of nesting of the sequence of
sequences, transforming it into one big sequence.

=== `for-each Function`

For each element `X`, in order, evaluates `Function run X`.

Returns `{}`.

=== `to-string`

Converts this sequence to a new #link(<string>)[string].

=== `to-list`

Converts this sequence to a new #link(<list>)[list].

=== `to-array`

Converts this sequence to a new #link(<array>)[array].

== Error <error>

Recoverable errors represent values that might fail. When they represent
successful results, they have all of the methods that the successful result
should have, in addition to `ok?` and `crash`. Otherwise, they only have `ok?`,
`message`, and `crash`.

Recoverable errors constructed by standard library/interpreter have values
returned by `ok?` and `message` constructed eagerly, at the time the error is
returned.

=== `ok?`

Returns true if the value represents success, false otherwise.

=== `message`

Only exists if the value represents an error.

Returns the string containing description of the error.

=== `crash`

Crashes the program with the same message as returned `message` if the value
represents an error, otherwise returns the recoverable error object itself.

== Pair <pair>

Pairs represent ordered pairs.
They have the following methods.

=== `a`

Returns the first item of the pair.

=== `b`

Returns the second item of the pair.

#pagebreak()

= Methods

This section describes the methods the standard library provides.

== `io`

Returns a stateless object with the following set of methods.

=== `print String` <io-print>

Prints string `String` to the standard output, followed by a newline, and
flushes the output buffer.

Returns a #link(<error>)[recoverable error].

Return value on success --- `io` object itself.

=== `raw-print String` <io-raw-print>

Prints string `String` to the standard output, without flushing or appending a
newline.

Returns a #link(<error>)[recoverable error].

Return value on success --- `io` object itself.

=== `write Bytes` <io-write>

Writes bytes in the list `Bytes` to the standard output.

Returns a #link(<error>)[recoverable error].

Return value on success --- `io` object itself.

=== `read-line`

Returns a #link(<error>)[recoverable error].

Reads from standard input until a newline or end of file (Consuming the
newline), and returns the result as a string, with the newline stripped.

Returns an error if it was called when end of the input stream was already
reached.
The line is returned normally if there were some characters to consume before
encountering end of stream.

Return value on error has an extra method --- `eof?`, which returns true if the
error happened due to being called when end of the input stream was already
reached, false otherwise.

=== `read N-Bytes`

Returns a #link(<error>)[recoverable error].

Reads at most `N-Bytes` (number, must be a positive integer) bytes from standard
input and returns them in a list.

If the returned list is empty, that means end of the input stream was reached.

=== `flush` <io-flush>

Flushes the standard output buffer.

Returns a #link(<error>)[recoverable error].

Return value on success --- `io` object itself.

=== `error`

Returns a stateless object with methods for printing to standard error.

==== `print String`

Like #link(<io-print>)[`io print String`], but prints to standard error, and
returns `io error` object on success.

==== `raw-print String`

Like #link(<io-raw-print>)[`io raw-print String`], but prints to standard error,
and returns `io error` object on success.

==== `write Bytes`

Like #link(<io-write>)[`io write Bytes`], but writes to standard error, and
returns `io error` object on success.

==== `flush`

Like #link(<io-flush>)[`io flush`], but flushes standard error, and returns the
`io error` object on success.

== `fs`

Returns a stateless object with the following set of methods.

=== `read Filename`

Returns a #link(<error>)[recoverable error].

Reads all of the contents of file with filename `Filename` (string) and returns
the result as a string.

Unlike in languages like C, this performs no line ending normalization --- all
of the bytes are preserved.

=== `write Filename String`

Writes string `String` into a file with filename `Filename` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

Unlike in languages like C, this performs no line ending normalization --- all
of the bytes are preserved.

=== `open-read Filename`

Returns a #link(<error>)[recoverable error].

Opens file with filename `Filename` (string) for reading and returns the read
handle. The methods of the read handle are described below.

==== `read N-Bytes`

Returns a #link(<error>)[recoverable error].

Reads at most `N-Bytes` (number, must be a positive integer) bytes from the file
and returns them in a list.

If the returned list is empty, that means end of file was reached.

This method crashes if the file was already closed.

==== `close`

Closes the file associated with the handle.

Returns a #link(<error>)[recoverable error].

Return value on success --- an empty object.

Attempt to close a closed file results in a recoverable error.

=== `open-write Filename`

Returns a #link(<error>)[recoverable error].

Opens file with filename `Filename` (string) for writing and returns the write
handle. The methods of the write handle are described below.

==== `write Bytes`

Writes bytes in the list `Bytes` to the file.

Returns a #link(<error>)[recoverable error].

Return value on success --- the write handle itself.

This method crashes if the file was already closed.

==== `flush`

Flushes the buffer associated with the file.

Returns a #link(<error>)[recoverable error].

Return value on success --- the write handle itself.

This method crashes if the file was already closed.

==== `close`

Closes the file associated with the handle.

Returns a #link(<error>)[recoverable error].

Return value on success --- an empty object.

=== `metadata Filename`

Returns a #link(<error>)[recoverable error].

Returns an object containing metadata for the file with name `Filename`.
The behavior is analogous to `stat`, so symlinks are followed.
If a symlink points to a file that does not exist, that is treated as if the
requested file does not exist.

The objects returned by the accessor methods returned by `metadata Filename` are
created when `metadata Filename` is called, so the accessor methods return same
instances every time instead of reconstructing them.

The returned object is described below.

==== `exists?`

Returns true if the file exists, false otherwise.

==== `file?`

Returns true if the file exists and is regular file, false otherwise

==== `dir?`

Returns true if the file exists and is a directory, false otherwise

==== `other?`

Returns true if the file exists and is neither a regular file, nor a directory,
false otherwise

==== `accessed`

Returns the time when the file was last accessed as number representing the Unix
timestamp, in seconds, or 0 if the file doesn't exist.

==== `modified`

Returns the time when the file was last modified as number representing the Unix
timestamp, in seconds, or 0 if the file doesn't exist.

==== `size`

Returns the total size of the file in bytes, or 0 if it doesn't exist, as a
number.

=== `real-path Filename`

Returns a #link(<error>)[recoverable error].

Returns the absolute path to file at path `Filename` (string), without `.`,
`..`, and symlinks.

The file must exist.

=== `rename Filename Filename'`

Renames the file at `Filename` (string) to `Filename'` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

=== `make-dir Dirname`

Creates an empty directory named `Dirname` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

=== `remove Filename`

Removes a non-directory file named `Filename` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

=== `remove-dir Dirname`

Removes an empty directory named `Dirname` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

=== `list-dir Dirname`

Returns a #link(<error>)[recoverable error].

Returns the list of all files in the directory named `Dirname` (string), as a
list of strings.
Each string contains only the name of the file listed, not absolute or relative
path.
The list excludes `.` and `..`.

=== `working-dir`

Returns a #link(<error>)[recoverable error].

Returns the path to the current working directory as a string.

=== `working-dir Directory`

Sets the current working directory to `Directory` (string).

Returns a #link(<error>)[recoverable error].

Return value on success --- `fs` object itself.

=== `separator`

Returns the path separator character as a number.

Constructs a new number every time it's called.

== `system`

Returns a stateless object with the following set of methods.

=== `args`

Returns the command line arguments passed to the program as a list of strings.
The list is guaranteed to have at least one element and first one corresponds to
the name of the entry point file.

=== `run Command`

Like #link(<run-command-input>)[`system run Command Input`], but with empty
standard input.
Does not construct the empty string for that.

=== `run Command Input` <run-command-input>

Runs the command described by the list of strings `Command` (First element is
the executable, the rest are arguments. The executable is searched in `$PATH` if
applicable), with its standard input being supplied from the string `Input`.

Returns a #link(<error>)[recoverable error].

Returns an object describing the result of the command. The object only has
accessor methods, which return objects created ahead of time instead of being
recreated with every call to the accessors.

Crashes on empty `Command` list.

The returned object is described below.

==== `stdout`

Returns the standard output of the command as a string.

==== `stderr`

Returns the standard error of the command as a string.

==== `exit-code`

Returns the exit code of the command as a number.

In case the command was terminated by signal $X$, the value is $-X$.

=== `time`

Returns a #link(<error>)[recoverable error].

Returns the current time as a number representing the Unix timestamp, in
seconds.

=== `exit Exit-Code`

Terminates the program with exit code `Exit-Code` (number, must be an integer).

The exact requirements for `Exit-Code` and how it is used are
platform-dependent.

== `utf-8`

Returns a stateless object with the following set of methods.

=== `to-bytes String`

Encodes the string `String` in UTF-8 and returns the result as a list of
numbers, with each element representing a byte.

=== `from-bytes Bytes`

Decodes the list of numbers `Bytes` as a list of UTF-8 bytes and returns the
result as a string.

== `env`

Returns a stateless object with the following set of methods.

=== `run Env Block`

Evaluates `Block run` under environment `Env`.

=== `bind Env Object`

Returns an object with same interface as `Object` (Including numeric tag),
except all of the methods run under environment `Env`.

The behavior is analogous to wrapping each method definition in
`env run Env [...]`, but doesn't require manually wrapping each individual
method definition.

== `eval String`

Evaluates string `String` as TrOOPL source code under a fresh lexical scope,
with current environment.

== `box Value`

Constructs a mutable box that holds `Value` by default.
The box has the following set of methods.

=== `set Value'`

Replaces the contents of the box to be `Value'`.

Returns the box itself.

=== `get`

Returns the value currently contained in the box.

== `array`

Returns a new #link(<array>)[standard array].

== `true`

Has the exact behavior of `core extend boolean {then-else A B (A)}`

== `false`

Has the exact behavior of `core extend boolean {then-else A B (B)}`

== `core`

Returns a stateless object with the following set of methods.

=== `extend`

Returns a stateless object with the following set of methods.

==== `boolean Minimal-Boolean`

Extends the default TrOOPL boolean `Minimal-Boolean` with methods of a
#link(<boolean>)[standard boolean].

Retains the extra methods `Minimal-Boolean` might have.

==== `number Minimal-Number`

Extends the default TrOOPL number `Minimal-Number` with methods of a
#link(<number>)[standard number].

Retains the extra methods `Minimal-Number` might have.

==== `string Minimal-String`

Extends the default TrOOPL string `Minimal-String` with methods of a
#link(<string>)[standard string].

Retains the extra methods `Minimal-String` might have.

This method does not delegate to `core extend list Minimal-List`.

==== `list Minimal-List`

Extends the default TrOOPL list `Minimal-List` with methods of a
#link(<list>)[standard list].

Retains the extra methods `Minimal-List` might have.

==== `array Minimal-Array`

Extends the default TrOOPL array `Minimal-Array` with methods of a
#link(<array>)[standard array].

Retains the extra methods `Minimal-Array` might have.

This method delegates to `core extend list Minimal-List` to add the list
methods.

==== `seq Minimal-Seq`

Extends the default TrOOPL sequence `Minimal-Seq` with methods of a
#link(<sequence>)[standard sequence].
This also includes every sequence produced by `next`.

Retains the extra methods `Minimal-Seq` might have.

==== `error Minimal-Error`

Extends the default TrOOPL recoverable error `Minimal-Error` with `crash`
from a #link(<error>)[standard recoverable error].

Retains the extra methods `Minimal-Error` might have.

=== `tag Number`

Returns an object with no methods, containing the same numeric tag as number
`Number`.

Returns an object with no numeric tag if `Number` doesn't have one.

=== `from-tag Minimal-Number`

Returns `Minimal-Number` filled with numeric methods according to
`Minimal-Number`'s numeric tag, without calling `core extend number`.

Crashes if `Minimal-Number` doesn't have a numeric tag.

=== `from-seq Seq`

Returns a default TrOOPL list constructed from the sequence `Seq`.

This method does not call `core extend list`.

== `filename`

Returns the filename of the file currently being executed.

Called by the interpreter once per each `eval` to add filenames to source code
positions during error reporting.

== `crash Message`

Crashes the program with message string `Message`.

== `import Filename`

Equivalent to `import () Filename`.

== `import Module-Env Filename`

Reads file `Filename` (string) and evaluates it as TrOOPL source under
environment `Module-Env`, then returns its result bound to that environment.

== `import-env Filename`

Equivalent to `import-env () Filename`.

== `import-env Module-Env Filename`

Reads file `Filename` (string) and evaluates it as TrOOPL source under
environment `Module-Env`, then returns its result (`Result`), bound to
`{Module-Env Result}`.

== `raw-import Filename`

Equivalent to `raw-import () Filename`.

== `raw-import Module-Env Filename`

Reads file `Filename` (string) and evaluates it as TrOOPL source under
environment `Module-Env`, then returns its result.

== `list`

Returns a stateless object with the following set of methods.

=== `<>`

Returns a new empty list.

=== `< Value`

Returns a list constructor with value `Value` commited as the first element.

The methods of a list constructor are described below.

==== `, Value'`

Returns a new list constructor with `Value'` commited as the last element of the
list in addition to whatever the constructor had commited before that.

==== `>`

Returns a new list consisting of all of the elements commited to the list
constructor.

=== `range Start End`

Returns a new list consisting of numbers from `Start` (inclusive) to `End`
(exclusive), with step of 1.

Does not perform any checks of `Start` and `End`, so it might result in a list
of negative or even fractional size.

=== `repeat Value Size`

Returns a new list of size `Size` where each element is `Value`.

== `pair A B`

Returns a new #link(<pair>)[ordered pair] of `A` and `B`.

== `seq`

Returns a stateless object with the following set of methods.

=== `range Start`

Returns a new infinite #link(<sequence>)[sequence] of numbers starting from
`Start`, where each element is 1 bigger than the previous one.

=== `repeat Value`

Returns a new lazy infinite #link(<sequence>)[sequence] where every element is
`Value`.

=== `iterate First Function`

Returns a new lazy infinite #link(<sequence>)[sequence] where first element is
`First`, and each subsequent element is computed by calling `Function run X`
where `X` is the last element of the sequence so far.

=== `single Value`

Returns a new #link(<sequence>)[sequence] that consist of a single element
`Value`.

== `while Condition-Block Loop-Block`

Evaluates `Condition-Block run`, and if its boolean result is true, evaluates
`Loop-Block run` and repeats the cycle.
If `Condition-Block run` returns false, iteration stops and the method returns
`{}`.

= Change log

== Version 0.1

- First named version

== Version 0.2

- Specified that sequence's methods expect `next` to have the same methods;
- Specified that standard library's methods expect to be ran in standard
  library's environment;
- Specified that `list range Start End` performs no checks;
- Fixed minor errors like typos in some descriptions.

== Version 0.3

- Upgraded to TrOOPL v0.3:
  - Added `Number log Other`;
  - Added `fs separator`;
  - Changed `filename` behavior;
  - Added `core from-tag Minimal-Number` behavior;
  - Made `system time` fallible;
  - Specified `core tag Number` for non-numeric `Number`;
  - Specified `Number to-string` behavior on integers;
  - Changed `Number mod Other` to mean floor division remainder;
  - Added `Number positive?`;
  - Specified `system run Command Input` behavior on empty `Input`;
  - Specified that `env bind Environment Object` retains numeric tag;
  - Specified that recoverable errors constructed by interpreter/standard
    library have fields constructed eagerly;
  - Specified behavior on closing a closed file.
- Specified that `Number // Other` avoids rounding errors;
