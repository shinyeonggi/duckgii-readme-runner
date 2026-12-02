from reportlab.lib.pagesizes import landscape, A4
from reportlab.pdfgen import canvas

pages = [
    ("Lecture 3. Sorting Algorithms", ["Data Structures, Week 3", "Goals: compare simple and efficient sorting methods", "Topics: bubble sort, insertion sort, merge sort, quick sort"]),
    ("Bubble Sort", ["Repeatedly swap adjacent elements that are out of order.", "After pass i, the i largest elements are in their final place.", "Time complexity: O(n^2) in the worst and average case.", "Stable and in-place."]),
    ("Insertion Sort", ["Build the sorted prefix one element at a time.", "Insert each new element into the correct position of the prefix.", "O(n^2) worst case, but O(n) when the input is almost sorted.", "Stable and in-place."]),
    ("Merge Sort", ["Divide the array into two halves and sort each half recursively.", "Merge the two sorted halves in linear time.", "Time complexity: O(n log n) in every case.", "Needs O(n) extra memory. Stable."]),
    ("Quick Sort", ["Pick a pivot and partition the array around it.", "Recursively sort the left and right partitions.", "Average O(n log n), worst case O(n^2) with bad pivots.", "In-place but not stable."]),
    ("Summary", ["Simple sorts: easy to write, slow on large inputs.", "Merge sort: predictable O(n log n), extra memory.", "Quick sort: fast in practice, careful pivot choice.", "Next week: heaps and heap sort."]),
]
c = canvas.Canvas("Sorting_Algorithms_Lecture.pdf", pagesize=landscape(A4))
w, h = landscape(A4)
for title, lines in pages:
    c.setFont("Helvetica-Bold", 32)
    c.drawString(60, h - 90, title)
    c.setFont("Helvetica", 20)
    y = h - 170
    for line in lines:
        c.drawString(80, y, "- " + line)
        y -= 44
    c.showPage()
c.save()
