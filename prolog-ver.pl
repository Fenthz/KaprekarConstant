% Directive - Runs 'main' automatically when the program starts.
:- initialization(main, main).

% Main - Controls the whole program.
main :-
    prompt(_, ''),                          % Removes the |: prompt symbol.            
    read_line_to_string(user_input, Line),  % Reads what is typed as a string.
    
    /* ( Condition -> Then ; Else )
    If 'parse-input' and 'valid' both succeed, 
    it runs 'kaprekar' and prints 'Steps = ...'
    Otherwise, it prints 'Invalid Input.'
    */
    (   parse_input(Line, N),
        valid(N) 
    ->  kaprekar(N, 0, Steps), 
        format("Steps = ~d~n", [Steps])
    ;   invalid_message(Msg), 
        format("~w~n", [Msg])
    ).

invalid_message('Invalid Input').           % A fact to store 'Invalid Input'.

% This turns the typed text into a number.
parse_input(Line, N) :-
    normalize_space(string(T), Line),               % Removes extra spaces at the start and end.
    string_chars(T, Cs),                            % Splits the text into a list of characters.
    Cs \== [],                                      % Rejects empty input.
    forall(member(C, Cs), char_type(C, digit)),     % Checks that every character is a digit.
    number_string(N, T).                            % Converts the text to a number // Leading zeros are fine (Ex. 0012 -> 12).

% Checks the rules of the problem.
valid(N) :-
    integer(N),         % Must be a whole number.
    N >= 1,             % Must fit in 4-digits (9999 is exlcuded).
    N =< 9998,
    N mod 1111 =\= 0.   % Numbers with identical digits are divisible by 1111, thus rejected.

% Main Predicate - Recursive.

/* Clause 1
The stopiing case.
When the number is 6174, 
the final count equals the current count.
*/
kaprekar(6174, Count, Count) :- !.      % '!' - A cut // Tells Prolog not to try Clause 2 for 6174.

% Clause 2
kaprekar(N, Count0, Count) :-
    digits4(N, Digits),             % Splits N into 4-digits.              
    msort(Digits, Asc),             % Sorts the digits smallest to biggest (Ascending).  
    reverse(Asc, Desc),             % Gives the biggest to smallest list (Descending).           
    digits_number(Desc, Big),       % Turns each list into a number (Big and Small).
    digits_number(Asc, Small),
    Next is Big - Small,            % Does the subtraction.

    /* 'pad4' and 'format'
    Prints the line (Ex. 8532 - 2358 = 6174).
    */
    pad4(Big, BigS),
    pad4(Small, SmallS),
    pad4(Next, NextS),
    format("~w - ~w = ~w~n", [BigS, SmallS, NextS]),

    Count1 is Count0 + 1,               % Adds one to the step counter.
    kaprekar(Next, Count1, Count).      % The predicate calls itself with 'Next' and the new count.

/* Gets each digit using '//' and 'mod'.
Ex. N = 12:
    D1 = 12 // 1000 = 0
    D2 = (12 // 100) mod 10 = 0
    D3 = (12 // 10) mod 10 = 1
    D4 = 12 mod 10 = 2

The result is [0, 0, 1, 2] - This is how leading zeros are handled.
*/
digits4(N, [D1, D2, D3, D4]) :-
    D1 is N // 1000,
    D2 is (N // 100) mod 10,
    D3 is (N // 10) mod 10,
    D4 is N mod 10.

/* Turns a list of digits into one number using 'fold1',
which goes through a list and combines the items one by one.

'Acc0' is the total so far, and 'Acc' is the new total.
*/
digits_number(Digits, Number) :-
    foldl([D, Acc0, Acc]>>(Acc is Acc0 * 10 + D), Digits, 0, Number).

/* Makes a number print with exactly 4-digits.

'~`0t~d~4|' - Means fill empty space with zeroes.
~d - Prints the number.
~4| - Sets the column width to 4.
*/
pad4(N, Atom) :-
    format(atom(Atom), '~`0t~d~4|', [N]).