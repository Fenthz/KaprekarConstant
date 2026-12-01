:- initialization(main, main).

main :-
    prompt(_, ''),
    read_line_to_string(user_input, Line),
    (   parse_input(Line, N), 
        valid(N) 
    ->  kaprekar(N, 0, Steps), 
        format("Steps = ~d~n", [Steps])
    ;   invalid_message(Msg), 
        format("~w~n", [Msg])
    ).

invalid_message('Invalid Input').

parse_input(Line, N) :-
    normalize_space(string(T), Line),
    string_chars(T, Cs),
    Cs \== [],
    forall(member(C, Cs), char_type(C, digit)),
    number_string(N, T).

valid(N) :-
    integer(N),
    N >= 1,
    N =< 9998,
    N mod 1111 =\= 0.

kaprekar(6174, Count, Count) :- !.          
kaprekar(N, Count0, Count) :-
    digits4(N, Digits),                     
    msort(Digits, Asc),                     
    reverse(Asc, Desc),                     
    digits_number(Desc, Big),
    digits_number(Asc, Small),
    Next is Big - Small,
    pad4(Big, BigS),
    pad4(Small, SmallS),
    pad4(Next, NextS),
    format("~w - ~w = ~w~n", [BigS, SmallS, NextS]),
    Count1 is Count0 + 1,
    kaprekar(Next, Count1, Count).

digits4(N, [D1, D2, D3, D4]) :-
    D1 is N // 1000,
    D2 is (N // 100) mod 10,
    D3 is (N // 10) mod 10,
    D4 is N mod 10.

digits_number(Digits, Number) :-
    foldl([D, Acc0, Acc]>>(Acc is Acc0 * 10 + D), Digits, 0, Number).

pad4(N, Atom) :-
    format(atom(Atom), '~`0t~d~4|', [N]).