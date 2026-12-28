library(survey)

# 1. Preprocessing --------------------------------------------------------
cat("\n1. Sampel GATS Indonesia 2021\n")
gats <- read.csv("ID_2021_GATS_Public_Use_20Mar2023.csv")
gats <- transform(gats,
  aktif = B01 %in% 1:2,
  upaya = match(D01, c(2, 1)) - 1,     # tidak = 0, ya = 1
  anjuran = match(D07, c(2, 1)) - 1,
  jk = factor(A01, 1:2, c("Pria", "Wanita")),
  pendidikan = cut(A04, c(0, 2, 3, 4, 6),
                   labels = c("SD atau kurang", "SMP", "SMA", "Perguruan tinggi")),
  wilayah = factor(Residence, 1:2, c("Kota", "Desa"))
)
# Pengunjung yang tidak ditanya status merokok melewati D07: tanpa anjuran tercatat.
lewat <- with(gats, D04 %in% 1 & D06 %in% 2 & is.na(D07))
gats$anjuran[lewat] <- 0

desain <- svydesign(~gatscluster, strata = ~gatsstrata, weights = ~gatsweight,
                    nest = TRUE, data = gats)
kunjung <- subset(desain, aktif & D04 == 1)
d <- subset(kunjung, AGE >= 15 & complete.cases(upaya, anjuran, AGE, jk, pendidikan, wilayah))
print(c(seluruh = nrow(gats), perokok_aktif = sum(gats$aktif),
        berkunjung = nrow(kunjung), lengkap = nrow(d)))
print(with(kunjung$variables, table(D06, D07, useNA = "ifany")))
print(with(d$variables, table(anjuran, upaya)))
cat("Proporsi upaya berhenti per kelompok, berbobot (0 = tanpa anjuran tercatat)\n")
print(svyby(~upaya, ~anjuran, d, svymean, vartype = "ci"))

# 2. Pengecekan asumsi ---------------------------------------------------
# Kontrol: usia dan jenis kelamin (PMC10676471), pendidikan (10.1093/ntr/ntq051),
# wilayah (10.22146/bkm.v42i06.27715). Semua studi mengukur upaya berhenti.
rumus <- upaya ~ anjuran + AGE + jk + pendidikan + wilayah
cat("\n2. Pemeriksaan asumsi\n")
cat("ID unik dan struktur klaster pada sampel analisis\n")
print(with(d$variables, c(ID_duplikat = sum(duplicated(caseid)),
                          strata = length(unique(gatsstrata)),
                          klaster = length(unique(interaction(gatsstrata, gatscluster))))))
# Responden dalam klaster yang sama dapat berkorelasi. svyglm memakai desain survei.
cat("Kolinearitas prediktor (GVIF)\n")
print(car::vif(lm(rumus, data = d$variables, weights = gatsweight)))
cat("Linearitas usia pada skala logit: uji tambahan suku kuadrat AGE\n")
cek_usia <- svyglm(update(rumus, . ~ . + I(AGE^2)), d, family = quasibinomial())
print(regTermTest(cek_usia, ~I(AGE^2)))

# 3. Regresi logistik: koefisien ------------------------------------------
cat("\n3. Koefisien logit, standard error, statistik t, dan nilai p\n")
model <- svyglm(rumus, d, family = quasibinomial())
print(coef(summary(model)))

# 4. Likelihood ratio test untuk model bersarang -------------------------
prediktor <- attr(terms(model), "term.labels")
cat("\n4a. LRT Rao-Scott: model lengkap dibanding model intersep saja\n")
print(regTermTest(model, prediktor, method = "LRT"))
cat("\n4b. LRT Rao-Scott: model lengkap dibanding model kontrol saja\n")
print(regTermTest(model, ~anjuran, method = "LRT"))

# 5. Uji Wald bersama untuk pendidikan -----------------------------------
cat("\n5. Uji Wald bersama untuk ketiga koefisien pendidikan\n")
print(regTermTest(model, ~pendidikan))

# 6. Odds ratio ----------------------------------------------------------
cat("\n6. OR kasar anjuran, lalu adjusted OR tiap koefisien (IK 95%)\n")
tabel_or <- function(m) {
  b <- coef(m)[-1]                     # intersep bukan perbandingan kelompok
  ci <- exp(confint(m)[names(b), , drop = FALSE])
  data.frame(variabel = names(b), OR = exp(b), bawah = ci[, 1], atas = ci[, 2],
             p = coef(summary(m))[names(b), 4], row.names = NULL)
}
kasar <- svyglm(upaya ~ anjuran, d, family = quasibinomial())
print(tabel_or(kasar))
hasil <- tabel_or(model)
print(hasil)

# 7. Probabilitas teradjustasi -------------------------------------------
cat("\n7. Probabilitas upaya berhenti pada distribusi kovariat yang sama\n")
kontrol <- update(model, . ~ . - anjuran)
prob <- svypredmeans(kontrol, ~anjuran, predictat = c(0, 1))
beda <- svycontrast(prob, c(-1, 1))
ringkas <- function(x, label) {
  ci <- confint(x, df = df.residual(model))
  data.frame(kelompok = label, estimasi = as.numeric(coef(x)),
             bawah = ci[, 1], atas = ci[, 2], row.names = NULL)
}
peluang <- rbind(ringkas(prob, c("Tanpa anjuran tercatat", "Dengan anjuran")),
                 ringkas(beda, "Selisih dengan - tanpa"))
print(peluang)

# 8. Sensitivitas terhadap alur pertanyaan D07 ---------------------------
cat("\n8. Hanya pengunjung yang ditanya status merokok dan menjawab D07\n")
ditanya <- subset(d, D06 == 1 & D07 %in% 1:2)
sens <- svyglm(rumus, ditanya, family = quasibinomial())
sensitivitas <- subset(tabel_or(sens), variabel == "anjuran")
print(with(ditanya$variables, table(anjuran, upaya)))
print(sensitivitas)

write.csv(hasil, "gats_aor.csv", row.names = FALSE)
write.csv(peluang, "gats_probabilitas.csv", row.names = FALSE)
write.csv(sensitivitas, "gats_sensitivitas.csv", row.names = FALSE)

