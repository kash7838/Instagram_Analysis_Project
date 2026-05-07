---------------------------------------- Analysis ----------------------------------------

# 1. Reward users who have been around the longest. Find the 5 oldest users.
select username from users
order by created_at
limit 5

# 2. We need a day for an upcoming ad campaign, what day of week do most user register on?
select date_format(created_at, '%W') as 'day of the week'
, count(*) as 'total registeration'
from users
group by 1
order by 2 desc

/*another way*/
select dayname(created_at) as day
, count(*) as total
from users
group by day
order by total desc
limit 3

# 3. Find the users who have never posted a photo, we are gonna run an email campaign for users.
select username 
from users u
left join photos p
on u.id = p.user_id
where p.id is null

# 4. we are running a new contest to see who can get the most likes on a single photo.
select u.username, p.id, p.image_url, count(*) as Total_Likes
from likes as l 
join photos as p on p.id = l.photo_id
join users as u on u.id = p.user_id
group by u.username, p.id, p.image_url
order by Total_Likes Desc
limit 1

/*another way*/
select username, p.id, p.image_url, count(*) as total
from photos p
inner join likes l on l.photo_id = p.id
inner join users u on p.user_id = u.id
group by p.id
order by total desc
limit 1;


# 5. How many times does the average user post?
/*total number of photos/total number of users*/
select round((select count(*) from photos)/(select count(*) from users)) "No. of posts per day by users"; 

# 6. user ranking by postings higher to lower
select u.username, count(p.image_url) as photo_count, 
rank() over (order by count(p.image_url) desc) as rnk
from users u
join photos p
on u.id = p.user_id
group by u.id, u.username
order by 2 desc
limit 5

# 7. Total Posts by users (longer version of SELECT COUNT(*)FROM photos)
select sum(up.total_post_per_user) as total_post_by_users
from (select u.username, count(p.image_url) as total_post_per_user
		from users u
        join photos p 
        on u.id = p.user_id
        group by u.id) as up
        
# 8. total numbers of users who have posted at least one time
select count(distinct(u.id)) as total_number_user_with_posts
from users u
join photos p on u.id = p.user_id

# 9. A brand wants to know which hashtags to use in a post
     /*What are the top 5 most commonly used hashtags?*/
select tag_name, count(tag_name) as total_tags
from tags t
join photo_tags p_t
on t.id = p_t.tag_id
group by t.id
order by 2 desc
limit 5

# 10. We have a small problem with bots on our site...
  /*Find users who have liked every single photo on the site*/
select u.id, username, count(u.id) as total_likes_by_user
from users u 
join likes l 
on u.id = l.user_id
group by u.id
having total_likes_by_user = (select count(*) from photos)

# 11. Find users who have never commented on a photo
SELECT COUNT(*) AS num_of_users_wo_comments
FROM users u
LEFT JOIN comments c ON u.id = c.user_id
WHERE c.user_id IS NULL

# 12. Find the percentage of our users who have either never commented on a photo or have commented on every photo
SELECT 
    tableA.total_A AS num_users_no_comments,
    ROUND(tableA.total_A / (SELECT COUNT(*) FROM users) * 100, 2) AS percent_no_comments,
    tableB.total_B AS num_users_like_all_photos,
    ROUND(tableB.total_B / (SELECT COUNT(*) FROM users) * 100, 2) AS percent_like_all_photos
FROM
(
    SELECT COUNT(*) AS total_A
    FROM users u
    LEFT JOIN comments c ON u.id = c.user_id
    GROUP BY u.id
    HAVING COUNT(c.id) = 0
) AS tableA
JOIN
(
    SELECT COUNT(*) AS total_B
    FROM users u
    JOIN likes l ON u.id = l.user_id
    GROUP BY u.id
    HAVING COUNT(DISTINCT l.photo_id) = (SELECT COUNT(*) FROM photos)
) AS tableB

# 13. Find users who have commented on a photo
select count(*) as total_users_with_comments 
from (
		select u.id
		from users u
		left join comments c
		on u.id = c.user_id
		group by u.id
		having COUNT(c.id) > 0
	) AS sub;

# 14. Find the percentage of our users who have either never commented on a photo or have commented on photos before
SELECT 
    tableA.total_A AS num_users_no_comments,
    ROUND(tableA.total_A / (SELECT COUNT(*) FROM users) * 100, 2) AS percent_no_comments,
    tableB.total_B AS num_users_with_comments,
    ROUND(tableB.total_B / (SELECT COUNT(*) FROM users) * 100, 2) AS percent_with_comments
FROM
(
    SELECT COUNT(*) AS total_A
    FROM (
        SELECT u.id
        FROM users u
        LEFT JOIN comments c ON u.id = c.user_id
        GROUP BY u.id
        HAVING COUNT(c.id) = 0
    ) AS sub_no_comments
) AS tableA
JOIN
(
    SELECT COUNT(*) AS total_B
    FROM (
        SELECT u.id
        FROM users u
        LEFT JOIN comments c ON u.id = c.user_id
        GROUP BY u.id
        HAVING COUNT(c.id) > 0
    ) AS sub_with_comments
) AS tableB;























