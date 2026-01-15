% *** GAME REPRESENTATION ***

% Declare statement_is_true as discontiguous to fix the warnings
:- discontiguous statement_is_true/5.

% Make predicates dynamic so they can be modified in tests
:- dynamic num_characters/1.
:- dynamic character_count/2.

% Game configuration - example values, adjust as needed
num_characters(7).

% Character types and their alignments
character_alignment(lover, good).
character_alignment(judge, good). 
character_alignment(enlightened, good).
character_alignment(empress, good).
character_alignment(oracle, good).
character_alignment(confessor, good).
character_alignment(knight, good).
character_alignment(scout, good).
character_alignment(jester, good).
character_alignment(architect, good).
character_alignment(minion, evil).
character_alignment(demon, evil).
character_alignment(shaman, evil).

% Character categories
character_category(lover, villager).
character_category(judge, villager).
character_category(enlightened, villager).
character_category(empress, villager).
character_category(oracle, villager).
character_category(confessor, villager).
character_category(knight, villager).
character_category(scout, villager).
character_category(jester, villager).
character_category(architect, villager).
character_category(minion, minion).
character_category(shaman, minion).
character_category(demon, demon).

% Define adjacency in the circle
adjacent(X, Y) :-
    num_characters(N),
    (Y is (X mod N) + 1 ;  % Next position
     Y is ((X - 2 + N) mod N) + 1).  % Previous position

% *** ASSIGNMENT GENERATION ***

% Generate a valid type assignment for each character, i.e., what their true type is.
% e.g., [1-lover, 2-minion, 3-enlightened, ...]
generate_assignment(Assignment) :-
    % Get all positions
    num_characters(N),
    findall(Pos, between(1, N, Pos), Positions),
    
    % Create a list with the correct number of each character type
    findall(Type, (character_alignment(Type, _), character_count(Type, Count), 
                  length(TypeList, Count), maplist(=(Type), TypeList)), TypeLists),
    flatten(TypeLists, AllTypes),

    % Generate a permutation of the types
    permutation(AllTypes, TypeAssignment),

    % Create position-type pairs
    pairs_keys_values(Assignment, Positions, TypeAssignment).    

% Check if an assignment is consistent with all claims
consistent_with_claims(Assignment, Claims) :-
    forall(member(claim(Pos, ClaimedType, Statement), Claims),
           consistent_claim(Pos, ClaimedType, Statement, Assignment, Claims)).

consistent_claim(Pos, ClaimedType, Statement, Assignment, Claims) :-
    % Get the true type from the assignment
    member(Pos-TrueType, Assignment),
    % Get the character's alignment
    character_alignment(TrueType, Alignment),
    
    % If true type is good, claimed type must match
    (Alignment = good -> ClaimedType = TrueType ; true),
    
    % If true type is good or claimed type is confessor, statement must be true
    ((Alignment = good ; ClaimedType = confessor) ->
        statement_is_true(Pos, ClaimedType, Statement, Assignment, Claims) ; true).

% *** STATEMENT EVALUATION ***

% Defines true statements for each character type.
% statement_is_true(Pos, ClaimedType, Statement, Assignment, Claims)

% Lover: says how many adjacent characters are evil
statement_is_true(Pos, lover, adjacent_evil(Count), Assignment, _) :-
    findall(AdjPos, adjacent(Pos, AdjPos), AdjacentPositions),
    count_evil_adjacent(AdjacentPositions, Assignment, 0, Count).

% Count the number of evil adjacent characters
% count_evil_adjacent(AdjacentPositions, Assignment, Accumulator, Count).
count_evil_adjacent([], _, Count, Count).
count_evil_adjacent([Pos|Rest], Assignment, Acc, Count) :-
    member(Pos-Type, Assignment),
    character_alignment(Type, Alignment),
    (Alignment = evil ->
        NewAcc is Acc + 1
    ;
        NewAcc = Acc
    ),
    count_evil_adjacent(Rest, Assignment, NewAcc, Count).

% Judge: says whether another character is lying
statement_is_true(_, judge, is_lying(Target, IsLying), Assignment, Claims) :-
    % Find the target's claimed type
    member(claim(Target, ClaimedType, _), Claims),
    % Find the target's true type
    member(Target-TrueType, Assignment),
    % Determine if the target is lying
    (ClaimedType \= TrueType -> IsLying = true ; IsLying = false).

% Enlightened: says direction of closest evil
statement_is_true(Pos, enlightened, closest_evil(Direction), Assignment, _) :-
    find_closest_evil_direction(Pos, Assignment, Direction).

find_closest_evil_direction(Pos, Assignment, Direction) :-
    % Find distance to closest evil in clockwise and counter-clockwise directions
    clockwise_distance_to_evil(Pos, Assignment, CWDist),
    counterclockwise_distance_to_evil(Pos, Assignment, CCWDist),
    % Compare distances
    (CWDist < CCWDist -> Direction = clockwise ;
     CCWDist < CWDist -> Direction = counterclockwise ;
     Direction = equidistant).

% Empress: says exactly one is evil among 3 characters
statement_is_true(_, empress, only_one_evil([P1, P2, P3]), Assignment, _) :-
    member(P1-Type1, Assignment),
    member(P2-Type2, Assignment),
    member(P3-Type3, Assignment),
    character_alignment(Type1, Align1),
    character_alignment(Type2, Align2),
    character_alignment(Type3, Align3),
    count_evil([Align1, Align2, Align3], 1).

% Count how many alignments are evil
count_evil(Alignments, Count) :-
    include(=(evil), Alignments, Evils),
    length(Evils, Count).

% Oracle: gives positions of two characters, one of which is a specific minion role (and not both)
statement_is_true(_, oracle, one_is_specific_minion([P1, P2], Type), Assignment, _) :-
    member(P1-Type1, Assignment),
    member(P2-Type2, Assignment),
    character_category(Type, minion),
    (Type1 = Type ; Type2 = Type),
    \+ (Type1 = Type, Type2 = Type).  % Not both

% Confessor: says whether they're good or evil
statement_is_true(Pos, confessor, alignment(Alignment), Assignment, _) :-
    member(Pos-Type, Assignment),
    character_alignment(Type, TrueAlignment),
    Alignment = TrueAlignment.

% Knight: says she can't die
% NOTE: the fact that knight is immortal has no consequences for the solver,
% since we are not dealing with the action of killing characters.
statement_is_true(Pos, knight, immortal(Pos), Assignment, _) :-
    member(Pos-knight, Assignment).

% *** SOLVING THE GAME ***

% Solve the game
solve_game(Claims, Assignment) :-
    generate_assignment(Assignment),
    consistent_with_claims(Assignment, Claims),
    format('Found consistent assignment: ~w~n', [Assignment]).

% Helper predicates for determining distances
clockwise_distance_to_evil(Pos, Assignment, Dist) :-
    num_characters(N),
    clockwise_search(Pos, Pos, Assignment, N, 0, Dist).

clockwise_search(_StartPos, CurrPos, Assignment, _N, Acc, Dist) :-
    member(CurrPos-Type, Assignment),
    character_alignment(Type, evil),
    Dist = Acc.
clockwise_search(StartPos, CurrPos, Assignment, N, Acc, Dist) :-
    NextPos is (CurrPos mod N) + 1,
    (NextPos = StartPos -> 
        Dist = 999  % No evil found in this direction
    ;
        NextAcc is Acc + 1,
        clockwise_search(StartPos, NextPos, Assignment, N, NextAcc, Dist)
    ).

counterclockwise_distance_to_evil(Pos, Assignment, Dist) :-
    num_characters(N),
    counterclockwise_search(Pos, Pos, Assignment, N, 0, Dist).

counterclockwise_search(_StartPos, CurrPos, Assignment, _N, Acc, Dist) :-
    member(CurrPos-Type, Assignment),
    character_alignment(Type, evil),
    Dist = Acc.
counterclockwise_search(StartPos, CurrPos, Assignment, N, Acc, Dist) :-
    PrevPos is ((CurrPos - 2 + N) mod N) + 1,
    (PrevPos = StartPos -> 
        Dist = 999  % No evil found in this direction
    ;
        NextAcc is Acc + 1,
        counterclockwise_search(StartPos, PrevPos, Assignment, N, NextAcc, Dist)
    ).

% ------------------------------------------------------------------------------------------------

% Example game state:

% Number of characters of each type.
character_count(lover, 1).
character_count(judge, 1).
character_count(enlightened, 1).
character_count(empress, 1).
character_count(oracle, 1).
character_count(confessor, 1).
character_count(knight, 1).
character_count(jester, 1).
character_count(architect, 1).
character_count(minion, 1).
character_count(shaman, 1).

% Claim made by character. Format: claim(Number, Type, Statement).

claim(1, oracle, one_is_specific_minion([2, 3], shaman)).
claim(2, enlightened, closest_evil(counterclockwise)).
claim(3, lover, adjacent_evil(1)).
claim(4, empress, only_one_evil([7, 6, 3])).
claim(5, enlightened, closest_evil(counterclockwise)).
claim(6, knight, immortal(6)).
claim(7, confessor, alignment(good)).

% Query to solve the game:
:- findall(claim(P, T, A), claim(P, T, A), Claims), solve_game(Claims, Assignment).