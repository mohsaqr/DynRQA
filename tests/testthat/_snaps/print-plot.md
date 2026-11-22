# print shows the settings and a short table

    Code
      print(fit)
    Output
      Auto-RQA, categorical: 2 sequences
      exact match | embed 1, delay 1 | min lines 2 diagonal, 2 vertical | theiler 0
       unit n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV
         s1 5 52.00 84.62      3    5 3.67 0.64  0.92     0   NA   NA  1.63 0.20
         s2 3 55.56 60.00      1    3 3.00    0    NA 80.00 2.00    2  1.08 0.33
       VENTR
          NA
           0

---

    Code
      print(summary(fit))
    Output
       unit n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV
         s1 5 52.00 84.62      3    5 3.67 0.64  0.92     0   NA   NA  1.63 0.20
         s2 3 55.56 60.00      1    3 3.00    0    NA 80.00 2.00    2  1.08 0.33
       VENTR
          NA
           0

