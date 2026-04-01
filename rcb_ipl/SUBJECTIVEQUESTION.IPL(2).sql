---- SUBJECTIVE QUESTIONS-----

-- 1.How does the toss decision affect the result of the match? (which visualizations could be used to present your answer better) And is the impact limited to only specific venues?

SELECT 
    v.Venue_Name,
    p.Player_Id,
    p.Player_Name,
    SUM(b.Runs_Scored) AS venue_total_runs,
    ROUND(SUM(b.Runs_Scored) / COUNT(DISTINCT m.Match_Id), 2) AS venue_avg_per_match,
    ROUND(o.overall_avg_per_match, 2) AS overall_avg_per_match,
    ROUND(
        (SUM(b.Runs_Scored) / COUNT(DISTINCT m.Match_Id)) 
        - o.overall_avg_per_match
    , 2) AS performance_difference
FROM ball_by_ball b
JOIN matches m 
    ON b.Match_Id = m.Match_Id
JOIN venue v 
    ON m.Venue_Id = v.Venue_Id
JOIN player p 
    ON b.Striker = p.Player_Id
JOIN (
        SELECT 
            b2.Striker,
            SUM(b2.Runs_Scored) / COUNT(DISTINCT m2.Match_Id) 
            AS overall_avg_per_match
        FROM ball_by_ball b2
        JOIN matches m2 
            ON b2.Match_Id = m2.Match_Id
        WHERE b2.Team_Batting = 2
        GROUP BY b2.Striker
     ) o 
     ON p.Player_Id = o.Striker
WHERE b.Team_Batting = 2
GROUP BY v.Venue_Name, p.Player_Id, p.Player_Name, o.overall_avg_per_match
HAVING venue_total_runs > 200
ORDER BY performance_difference DESC;

-- 2.Suggest some of the players who would be best fit for the team.

SELECT 
    p.Player_Name,
    SUM(b.Runs_scored) AS total_runs
FROM Ball_by_Ball b
JOIN Player p 
    ON b.Striker = p.Player_Id
JOIN Matches m 
    ON b.Match_Id = m.Match_Id
WHERE (m.Team_1 = 2 OR m.Team_2 = 2)
AND b.Innings_No = 
    CASE 
        WHEN m.Team_1 = 2 THEN 1 
        ELSE 2 
    END
GROUP BY p.Player_Name
ORDER BY total_runs DESC
LIMIT 10;

-- 3.What are some of the parameters that should be focused on whileselecting the players?

SELECT 
    p.Player_Name,
    SUM(b.Runs_scored) AS runs_in_wins
FROM Ball_by_Ball b
JOIN Matches m ON b.Match_Id = m.Match_Id
JOIN Player p ON b.Striker = p.Player_Id
WHERE (m.Team_1 = 2 OR m.Team_2 = 2)
AND m.Match_Winner = 2
GROUP BY p.Player_Name
ORDER BY runs_in_wins DESC
LIMIT 5;
-------------
SELECT 
    p.Player_Name,
    COUNT(w.Player_Out) AS wickets_in_wins
FROM Wicket_Taken w
JOIN Ball_by_Ball b 
    ON w.Match_Id = b.Match_Id 
    AND w.Over_Id = b.Over_Id 
    AND w.Ball_Id = b.Ball_Id
JOIN Matches m ON b.Match_Id = m.Match_Id
JOIN Player p ON b.Bowler = p.Player_Id
WHERE (m.Team_1 = 2 OR m.Team_2 = 2)
AND m.Match_Winner = 2
GROUP BY p.Player_Name
ORDER BY wickets_in_wins DESC
LIMIT 5;

-- 5
SELECT 
    p.Player_Name,
    COUNT(DISTINCT m.Match_Id) AS matches_played,
    SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) AS wins_with_player,
    ROUND(
        (SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END)
        / COUNT(DISTINCT m.Match_Id)) * 100,
    2) AS win_percentage_with_player
FROM matches m
JOIN player_match pm 
    ON m.Match_Id = pm.Match_Id
JOIN player p 
    ON pm.Player_Id = p.Player_Id
WHERE m.Team_1 = 2 OR m.Team_2 = 2
GROUP BY p.Player_Id, p.Player_Name
ORDER BY win_percentage_with_player DESC;


-- 4. Which players offer versatility in their skills and can contributeeffectively with both bat and ball? (can you visualize the data for the same)

SELECT 
    p.Player_Name,
    SUM(CASE WHEN b.Striker = p.Player_Id THEN b.runs_Scored ELSE 0 END) AS total_runs,
    COUNT(CASE WHEN b.Bowler = p.Player_Id THEN w.Player_Out END) AS total_wickets
FROM Player p
JOIN Player_Match pm 
    ON p.Player_Id = pm.Player_Id
JOIN Ball_by_Ball b 
    ON pm.Match_Id = b.Match_Id
LEFT JOIN Wicket_Taken w 
    ON b.Match_Id = w.Match_Id
    AND b.Over_Id = w.Over_Id
    AND b.Ball_Id = w.Ball_Id
WHERE pm.Team_Id = 2  -- replace with RCB team id
GROUP BY p.Player_Name
ORDER BY total_runs DESC;

-- 5. Are there players whose presence positively influences the morale and performance of the team? (justify your answer using visualization)

SELECT 
    p.Player_Name,
    COUNT(DISTINCT m.Match_Id) AS matches_played,
    SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) AS wins_with_player,
    ROUND(
        (SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END)
        / COUNT(DISTINCT m.Match_Id)) * 100,
    2) AS win_percentage_with_player
FROM matches m
JOIN player_match pm 
    ON m.Match_Id = pm.Match_Id
JOIN player p 
    ON pm.Player_Id = p.Player_Id
WHERE m.Team_1 = 2 OR m.Team_2 = 2
GROUP BY p.Player_Id, p.Player_Name
ORDER BY win_percentage_with_player DESC;

-- 8. Analyze the impact of home-ground advantage on team performance and identify strategies to maximize this advantage for RCB.

SELECT 
    COUNT(*) AS total_home_matches,
    SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) AS home_wins,
    SUM(CASE 
            WHEN m.Match_Winner IS NOT NULL 
                 AND m.Match_Winner != 2 
            THEN 1 
            ELSE 0 
        END) AS home_losses,
    ROUND(
        SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS home_win_percentage
FROM Matches m
JOIN Venue v 
    ON m.Venue_Id = v.Venue_Id
WHERE v.Venue_Name = 'M Chinnaswamy Stadium'
AND (m.Team_1 = 2 OR m.Team_2 = 2);

-- 9. Come up with a visual and analytical analysis of the RCB's past season's performance and potential reasons for them not winning a trophy.
SELECT 
    m.Season_Id,
    COUNT(DISTINCT m.Match_Id) AS total_matches,
    SUM(CASE 
        WHEN m.Match_Winner = 2 THEN 1 
        ELSE 0 
    END) AS wins,
    COUNT(DISTINCT m.Match_Id) 
    - SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) AS losses,
    ROUND(
        SUM(CASE WHEN m.Match_Winner = 2 THEN 1 ELSE 0 END) 
        / COUNT(DISTINCT m.Match_Id) * 100
    ,2) AS win_percentage,
    SUM(b.Runs_Scored) AS total_runs_scored
FROM matches m
JOIN ball_by_ball b
    ON m.Match_Id = b.Match_Id
WHERE (m.Team_1 = 2 OR m.Team_2 = 2)
AND b.Team_Batting = 2
GROUP BY m.Season_Id
ORDER BY m.Season_Id;

-- 11. In the "Match" table, some entries in the "Opponent_Team" column are incorrectly spelled as "Delhi_Capitals" instead of "Delhi_Daredevils". Write an SQL query to replace all occurrences of "Delhi_Capitals" with "Delhi_Daredevils".

UPDATE Team
SET Team_Name = 'Delhi Daredevils'
WHERE Team_Name = 'Delhi Capitals';
