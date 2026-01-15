:- begin_tests(demon_bluff).
:- use_module(library(plunit)).

% Load the main solver code
:- consult(solver).

% Test adjacency
test(adjacent) :-
    retract(num_characters(_)),
    assertz(num_characters(10)),
    % Test adjacency
    once(adjacent(1, 2)),
    once(adjacent(1, 10)),
    once(adjacent(2, 1)),
    once(adjacent(2, 3)),
    \+ adjacent(1, 3),
    \+ adjacent(1, 9),
    \+ adjacent(2, 4),
    \+ adjacent(2, 10).

% Test character alignments
test(character_alignment) :-
    character_alignment(lover, good),
    character_alignment(minion, evil),
    \+ character_alignment(lover, evil),
    \+ character_alignment(minion, good).

% test generate_assignment
test(generate_assignment) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 1)),
    assertz(character_count(enlightened, 1)),
    assertz(character_count(empress, 1)),
    assertz(character_count(oracle, 1)),
    % Test generate_assignment
    once(generate_assignment([1-lover, 2-minion, 3-enlightened, 4-empress, 5-oracle])),
    once(generate_assignment([1-minion, 2-enlightened, 3-empress, 4-oracle, 5-lover])),
    \+ generate_assignment([1-lover, 2-lover, 3-lover, 4-lover, 5-lover]),
    \+ generate_assignment([1-minion, 2-minion, 3-enlightened, 4-empress, 5-oracle]).

% Test consistent_with_claims
test(consistent_with_claims) :-
    % Temporarily override num_characters/1 and character_count/2 for testing
    retract(num_characters(_)),
    assertz(num_characters(3)),
    retractall(character_count(_, _)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 1)),
    assertz(character_count(judge, 1)),
    % Given some claims
    % In this case, both judges may be minions, since they are both accusing the other,
    % and the lover has both judges as adjacent so it does not give any information.
    GameClaims = [
        claim(1, lover, adjacent_evil(1)),
        claim(2, judge, is_lying(3, true)),
        claim(3, judge, is_lying(2, true))
    ],
    % Test consistent_with_claims
    consistent_with_claims([1-lover, 2-minion, 3-judge], GameClaims),
    consistent_with_claims([1-lover, 2-judge, 3-minion], GameClaims),
    \+ consistent_with_claims([1-judge, 2-lover, 3-minion], GameClaims),
    \+ consistent_with_claims([1-judge, 2-minion, 3-lover], GameClaims),
    \+ consistent_with_claims([1-judge, 2-judge, 3-judge], GameClaims).

% Test count_evil_adjacent
test(count_evil_adjacent) :-
    once(count_evil_adjacent([2, 4], [1-lover, 2-minion, 3-judge, 4-judge], 0, 1)),
    once(count_evil_adjacent([2, 4], [1-lover, 2-judge, 3-judge, 4-minion], 0, 1)),
    once(count_evil_adjacent([2, 4], [1-lover, 2-judge, 3-minion, 4-judge], 0, 0)),
    once(count_evil_adjacent([3, 4], [1-lover, 2-judge, 3-minion, 4-judge], 0, 1)),
    once(count_evil_adjacent([3, 4], [1-lover, 2-judge, 3-minion, 4-minion], 0, 2)).

% Test lover statement
test(lover_statement) :-
    % Temporarily override num_characters/1 and character_count/2 for testing
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 2)),
    assertz(character_count(judge, 2)),
    % Test lover statement
    once(statement_is_true(1, lover, adjacent_evil(2), [1-lover, 2-minion, 3-judge, 4-judge, 5-minion], _)),
    once(statement_is_true(2, lover, adjacent_evil(1), [1-minion, 2-lover, 3-judge, 4-judge, 5-minion], _)),
    once(statement_is_true(3, lover, adjacent_evil(0), [1-minion, 2-judge, 3-lover, 4-judge, 5-minion], _)),
    once(statement_is_true(4, lover, adjacent_evil(1), [1-minion, 2-judge, 3-judge, 4-lover, 5-minion], _)),
    \+ once(statement_is_true(1, lover, adjacent_evil(0), [1-lover, 2-minion, 3-judge, 4-judge, 5-minion], _)).

% Test find_closest_evil_direction
test(find_closest_evil_direction) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(enlightened, 1)),
    assertz(character_count(judge, 2)),
    assertz(character_count(minion, 2)),
    
    % Test case 1: Evil is closer in clockwise direction
    once(find_closest_evil_direction(1, [1-enlightened, 2-judge, 3-minion, 4-judge, 5-judge], clockwise)),
    
    % Test case 2: Evil is closer in counterclockwise direction
    once(find_closest_evil_direction(3, [1-judge, 2-judge, 3-enlightened, 4-judge, 5-minion], counterclockwise)),
    
    % Test case 3: Evil is equidistant in both directions
    once(find_closest_evil_direction(3, [1-minion, 2-judge, 3-enlightened, 4-judge, 5-minion], equidistant)),
    
    % Test case 4: No evil in the game => equidistant by default
    once(find_closest_evil_direction(1, [1-enlightened, 2-judge, 3-judge, 4-judge, 5-judge], equidistant)),
    
    % Test case 5: Evil is adjacent in both directions
    once(find_closest_evil_direction(2, [1-minion, 2-enlightened, 3-minion, 4-judge, 5-judge], equidistant)),
    
    % Test case 6: Evil is two steps away in both directions
    once(find_closest_evil_direction(3, [1-minion, 2-judge, 3-enlightened, 4-judge, 5-minion], equidistant)),
    
    % Test case 7: Evil is one step clockwise, two steps counterclockwise
    once(find_closest_evil_direction(2, [1-judge, 2-enlightened, 3-minion, 4-judge, 5-judge], clockwise)),
    
    % Test case 8: Evil is two steps clockwise, one step counterclockwise
    once(find_closest_evil_direction(2, [1-judge, 2-enlightened, 3-judge, 4-judge, 5-minion], counterclockwise)).

% Test judge's statement_is_true
test(judge_statement) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(judge, 2)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 1)),
    assertz(character_count(enlightened, 1)),

    Claims1 = [
        claim(1, judge, is_lying(3, true)),
        claim(2, lover, adjacent_evil(1)),
        claim(3, lover, adjacent_evil(0))  % Claiming to be lover but is actually minion
    ],
    once(statement_is_true(1, judge, is_lying(3, true), [1-judge, 2-lover, 3-minion, 4-enlightened, 5-judge], Claims1)),
    once(statement_is_true(1, judge, is_lying(2, false), [1-judge, 2-lover, 3-minion, 4-enlightened, 5-judge], Claims1)),
    once(statement_is_true(1, judge, is_lying(1, false), [1-judge, 2-lover, 3-minion, 4-enlightened, 5-judge], Claims1)),
    \+ once(statement_is_true(1, judge, is_lying(1, true), [1-judge, 2-lover, 3-minion, 4-enlightened, 5-judge], Claims1)).


% Test empress statement
test(empress_statement) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(empress, 1)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 2)),
    assertz(character_count(enlightened, 1)),

    once(statement_is_true(_, empress, only_one_evil([1, 2, 3]), [1-lover, 2-minion, 3-enlightened, 4-empress, 5-minion], _)),
    once(statement_is_true(_, empress, only_one_evil([3, 4, 5]), [1-lover, 2-minion, 3-enlightened, 4-empress, 5-minion], _)),
    once(statement_is_true(_, empress, only_one_evil([2, 3, 4]), [1-lover, 2-minion, 3-enlightened, 4-empress, 5-minion], _)),
    \+ once(statement_is_true(_, empress, only_one_evil([1, 3, 4]), [1-lover, 2-minion, 3-enlightened, 4-empress, 5-minion], _)),
    \+ once(statement_is_true(_, empress, only_one_evil([1, 2, 5]), [1-lover, 2-minion, 3-enlightened, 4-empress, 5-minion], _)).

test(empress_statement_all_evil_types) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(empress, 1)),
    assertz(character_count(lover, 2)),
    assertz(character_count(demon, 1)),
    assertz(character_count(enlightened, 1)),

    % Demon should be detected as evil
    once(statement_is_true(_, empress, only_one_evil([1, 2, 3]), [1-lover, 2-demon, 3-enlightened, 4-empress, 5-lover], _)),
    % No evil among positions 1, 3, 4 should fail
    \+ once(statement_is_true(_, empress, only_one_evil([1, 3, 4]), [1-lover, 2-demon, 3-enlightened, 4-empress, 5-lover], _)).

test(empress_statement_shaman) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(empress, 1)),
    assertz(character_count(lover, 2)),
    assertz(character_count(shaman, 1)),
    assertz(character_count(enlightened, 1)),

    % Shaman should be detected as evil
    once(statement_is_true(_, empress, only_one_evil([1, 2, 3]), [1-lover, 2-shaman, 3-enlightened, 4-empress, 5-lover], _)),
    % No evil among positions 1, 3, 4 should fail
    \+ once(statement_is_true(_, empress, only_one_evil([1, 3, 4]), [1-lover, 2-shaman, 3-enlightened, 4-empress, 5-lover], _)).

test(empress_statement_mixed_evil) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(empress, 1)),
    assertz(character_count(lover, 1)),
    assertz(character_count(minion, 1)),
    assertz(character_count(demon, 1)),
    assertz(character_count(enlightened, 1)),

    % Two evils (minion + demon) among 3 positions should fail
    \+ once(statement_is_true(_, empress, only_one_evil([1, 2, 3]), [1-minion, 2-demon, 3-enlightened, 4-empress, 5-lover], _)),
    % Exactly one evil (demon) among positions 2, 3, 4 should succeed
    once(statement_is_true(_, empress, only_one_evil([2, 3, 4]), [1-minion, 2-demon, 3-enlightened, 4-empress, 5-lover], _)).

% Test solve_game
test(solve_game_1) :-
    retract(num_characters(_)),
    assertz(num_characters(5)),
    retractall(character_count(_, _)),
    assertz(character_count(lover, 1)),
    assertz(character_count(judge, 1)),
    assertz(character_count(enlightened, 1)),
    assertz(character_count(confessor, 1)),
    assertz(character_count(minion, 1)),

    Claims = [
        claim(1, lover, adjacent_evil(1)),
        claim(2, judge, is_lying(1, false)),
        claim(3, enlightened, closest_evil(clockwise)),
        claim(4, confessor, alignment(good)),
        claim(5, lover, adjacent_evil(1))
    ],
    
    % Test solve_game
    once(solve_game(Claims, [1-lover, 2-judge, 3-enlightened, 4-confessor, 5-minion])),
    \+ solve_game(Claims, [1-judge, 2-lover, 3-enlightened, 4-confessor, 5-minion]).

% Based on an actual game
test(solve_game_2) :-
    retract(num_characters(_)),
    assertz(num_characters(6)),
    retractall(character_count(_, _)),
    assertz(character_count(judge, 1)),
    assertz(character_count(enlightened, 1)),
    assertz(character_count(empress, 1)),
    assertz(character_count(oracle, 1)),
    assertz(character_count(confessor, 1)),
    assertz(character_count(minion, 1)),
    Claims = [
      claim(1, confessor, alignment(good)),
      claim(2, empress, only_one_evil([6, 1, 4])),
      claim(3, judge, is_lying(1, false)),
      claim(4, enlightened, closest_evil(counterclockwise)),
      claim(5, empress, only_one_evil([4, 1, 2])),
      claim(6, oracle, one_is_specific_minion([2, 1], minion))
    ],
    once(solve_game(Claims, [1-confessor, 2-minion, 3-judge, 4-enlightened, 5-empress, 6-oracle])).

% Based on another actual game
test(solve_game_3) :-
    retract(num_characters(_)),
    assertz(num_characters(7)),
    retractall(character_count(_, _)),
    assertz(character_count(lover, 1)),
    assertz(character_count(judge, 1)),
    assertz(character_count(enlightened, 1)),
    assertz(character_count(empress, 1)),
    assertz(character_count(confessor, 1)),
    assertz(character_count(minion, 1)),
    assertz(character_count(knight, 1)),

    Claims = [
        claim(1, lover, adjacent_evil(0)),
        claim(2, judge, is_lying(3, true)),
        claim(3, lover, adjacent_evil(1)),
        claim(4, empress, only_one_evil([7, 6, 3])),
        claim(5, enlightened, closest_evil(counterclockwise)),
        claim(6, knight, immortal(6)),
        claim(7, confessor, alignment(good))
    ],

    once(solve_game(Claims, [1-lover, 2-judge, 3-minion, 4-empress, 5-enlightened, 6-knight, 7-confessor])).
    

:- end_tests(demon_bluff).

:- run_tests.
