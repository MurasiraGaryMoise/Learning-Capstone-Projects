-- all books currently checked out, with member name and due date
SELECT title,name AS member_name,due_date FROM loans 
INNER JOIN books ON loans.book_id=books.book_id 
INNER JOIN members ON loans.member_id=members.member_id 
WHERE return_date IS null;

-- all overdue loans and calculate fines (e.g. $0.50/day late)
UPDATE loans 
SET fine_amount=((CURDATE()-due_date)*0.50) 
WHERE CURDATE() > due_date 
AND 
return_date IS null;

-- Top 5 most borrowed books
SELECT title,COUNT(*) as total_books_loaned FROM (select books.title,loans.book_id from loans INNER JOIN books ON loans.book_id=books.book_id) AS listed_books GROUP BY book_id ORDER BY total_books_loaned DESC LIMIT 5;

-- Members who haven't returned a book in over 30 days
SELECT members.name FROM loans INNER JOIN members ON loans.member_id=members.member_id WHERE CURDATE()- due_date > 29 AND return_date IS NULL;

-- Authors with more than 2 books in the library
SELECT authors.name FROM books INNER JOIN authors ON books.author_id=authors.author_id GROUP BY authors.name HAVING COUNT(*) > 2;

-- Members with zero loans ever (using `LEFT JOIN`)
 select * from members LEFT JOIN loans ON members.member_id=loans.member_id WHERE loans.member_id IS NULL;

-- Monthly loan trends (loans grouped by month)
select MONTH(loan_date), YEAR(loan_date), COUNT(*) FROM loans GROUP BY YEAR(loan_date), MONTH(loan_date);

-- Books currently available vs. fully checked out
SELECT title, IF(available_copies>0, 'AVAILABLE', 'FULLY CHECKED OUT') AS status FROM books;

-- Staff member who has processed the most loans
SELECT names, COUNT(*) AS final_count FROM (SELECT staff.name AS names,loans.staff_id AS ids FROM loans INNER JOIN staff ON loans.staff_id=staff.staff_id) AS LISTER GROUP BY ids ORDER BY final_count DESC LIMIT 1;