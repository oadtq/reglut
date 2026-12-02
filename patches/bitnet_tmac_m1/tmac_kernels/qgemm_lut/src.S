	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 14, 0	sdk_version 27, 0
	.globl	_qgemm_lut_t1_int8_m1024_k8192_n1_b2
	.p2align	2
_qgemm_lut_t1_int8_m1024_k8192_n1_b2:
Lfunc_begin0:
	.file	1 "." "IRModule.CodeGenLLVM"
	.loc	1 0 0
	.cfi_startproc
	stp	x26, x25, [sp, #-80]!
	stp	x24, x23, [sp, #16]
	stp	x22, x21, [sp, #32]
	stp	x20, x19, [sp, #48]
	stp	x29, x30, [sp, #64]
	.cfi_def_cfa_offset 80
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
Ltmp0:
	cmp	w2, #6
	b.ne	LBB0_105
Ltmp1:
	cbz	x0, LBB0_106
Ltmp2:
	cbz	x1, LBB0_107
Ltmp3:
	ldr	w8, [x1]
Ltmp4:
	cmp	w8, #13
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp5:
	mov	w9, #8344
	and	w8, w8, w9
	ccmp	w8, #0, #4, ls
	b.eq	LBB0_98
Ltmp6:
	ldr	w8, [x1, #4]
Ltmp7:
	cmp	w8, #13
	b.hi	LBB0_99
Ltmp8:
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp9:
	mov	w9, #8344
	tst	w8, w9
	b.eq	LBB0_99
Ltmp10:
	ldr	w8, [x1, #8]
Ltmp11:
	cmp	w8, #13
	b.hi	LBB0_100
Ltmp12:
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp13:
	mov	w9, #8344
	tst	w8, w9
	b.eq	LBB0_100
Ltmp14:
	ldr	w8, [x1, #12]
Ltmp15:
	cmp	w8, #13
	b.hi	LBB0_101
Ltmp16:
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp17:
	mov	w9, #8344
	tst	w8, w9
	b.eq	LBB0_101
Ltmp18:
	ldr	w8, [x1, #16]
Ltmp19:
	cmp	w8, #13
	b.hi	LBB0_102
Ltmp20:
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp21:
	mov	w9, #8344
	tst	w8, w9
	b.eq	LBB0_102
Ltmp22:
	ldr	w8, [x1, #20]
Ltmp23:
	cmp	w8, #13
	b.hi	LBB0_103
Ltmp24:
	mov	w9, #1
	lsl	w8, w9, w8
Ltmp25:
	mov	w9, #8344
	tst	w8, w9
	b.eq	LBB0_103
Ltmp26:
	ldr	x20, [x0]
Ltmp27:
	cbz	x20, LBB0_108
Ltmp28:
	ldr	w8, [x20, #16]
	cmp	w8, #3
	b.ne	LBB0_109
Ltmp29:
	ldr	x17, [x0, #8]
Ltmp30:
	cbz	x17, LBB0_110
Ltmp31:
	ldr	w8, [x17, #16]
	cmp	w8, #3
	b.ne	LBB0_111
Ltmp32:
	ldr	x14, [x0, #16]
Ltmp33:
	cbz	x14, LBB0_112
Ltmp34:
	ldr	w8, [x14, #16]
	cmp	w8, #3
	b.ne	LBB0_113
Ltmp35:
	ldr	x12, [x0, #24]
Ltmp36:
	cbz	x12, LBB0_114
Ltmp37:
	ldr	w8, [x12, #16]
	cmp	w8, #2
	b.ne	LBB0_115
Ltmp38:
	ldr	x9, [x0, #32]
Ltmp39:
	cbz	x9, LBB0_116
Ltmp40:
	ldr	w8, [x9, #16]
	cmp	w8, #2
	b.ne	LBB0_117
Ltmp41:
	ldr	x8, [x0, #40]
Ltmp42:
	cbz	x8, LBB0_118
Ltmp43:
	ldr	w10, [x8, #16]
	cmp	w10, #2
	b.ne	LBB0_119
Ltmp44:
	ldrb	w10, [x20, #20]
	cmp	w10, #1
	b.ne	LBB0_120
Ltmp45:
	ldrb	w10, [x20, #21]
	cmp	w10, #8
	b.ne	LBB0_120
Ltmp46:
	ldrh	w10, [x20, #22]
	cmp	w10, #1
	b.ne	LBB0_120
Ltmp47:
	ldr	x10, [x20, #24]
Ltmp48:
	ldr	w11, [x10]
	cmp	w11, #1
	b.ne	LBB0_121
Ltmp49:
	ldr	w11, [x10, #8]
	cmp	w11, #2048
	b.ne	LBB0_122
Ltmp50:
	ldr	w10, [x10, #16]
Ltmp51:
	cmp	w10, #512
	b.ne	LBB0_123
Ltmp52:
	ldr	x24, [x20, #32]
Ltmp53:
	ldr	w0, [x20, #12]
Ltmp54:
	ldr	x2, [x20]
Ltmp55:
	ldp	x23, x22, [x17, #24]
Ltmp56:
	ldr	x1, [x17]
Ltmp57:
	ldp	x21, x19, [x14, #24]
Ltmp58:
	ldr	x3, [x14]
Ltmp59:
	ldp	x7, x16, [x12, #24]
Ltmp60:
	ldr	x4, [x12]
Ltmp61:
	ldp	x15, x13, [x9, #24]
Ltmp62:
	ldr	x5, [x9]
Ltmp63:
	ldp	x11, x10, [x8, #24]
Ltmp64:
	ldr	x6, [x8]
Ltmp65:
	cbz	x24, LBB0_35
Ltmp66:
	ldr	w25, [x24, #16]
	cmp	w25, #1
	b.ne	LBB0_124
Ltmp67:
	ldr	w24, [x24, #8]
Ltmp68:
	cmp	x24, #512
	b.ne	LBB0_124
Ltmp69:
LBB0_35:
	ldr	x24, [x20, #40]
	cbnz	x24, LBB0_125
Ltmp70:
	ldr	w20, [x20, #8]
Ltmp71:
	cmp	w20, #1
	b.ne	LBB0_126
Ltmp72:
	cbz	x2, LBB0_127
Ltmp73:
	ldrb	w20, [x17, #20]
	cbnz	w20, LBB0_128
Ltmp74:
	ldrb	w20, [x17, #21]
	cmp	w20, #8
	b.ne	LBB0_128
Ltmp75:
	ldrh	w20, [x17, #22]
	cmp	w20, #1
	b.ne	LBB0_128
Ltmp76:
	ldr	w20, [x23]
	cmp	w20, #1
	b.ne	LBB0_129
Ltmp77:
	ldr	w20, [x23, #8]
	cmp	w20, #2048
	b.ne	LBB0_130
Ltmp78:
	ldr	w20, [x23, #16]
	cmp	w20, #16
	b.ne	LBB0_131
Ltmp79:
	cbz	x22, LBB0_47
Ltmp80:
	ldr	w20, [x22, #16]
	cmp	w20, #1
	b.ne	LBB0_132
Ltmp81:
	ldr	w20, [x22, #8]
	cmp	x20, #16
	b.ne	LBB0_132
Ltmp82:
LBB0_47:
	ldr	x20, [x17, #40]
	cbnz	x20, LBB0_133
Ltmp83:
	ldr	w20, [x17, #8]
	cmp	w20, #1
	b.ne	LBB0_134
Ltmp84:
	ldr	w17, [x17, #12]
Ltmp85:
	cmp	w0, w17
	b.ne	LBB0_135
Ltmp86:
	cbz	x1, LBB0_136
Ltmp87:
	ldrb	w17, [x14, #20]
	cmp	w17, #2
	b.ne	LBB0_137
Ltmp88:
	ldrb	w17, [x14, #21]
	cmp	w17, #16
	b.ne	LBB0_137
Ltmp89:
	ldrh	w17, [x14, #22]
	cmp	w17, #1
	b.ne	LBB0_137
Ltmp90:
	ldr	w17, [x21]
	cmp	w17, #1
	b.ne	LBB0_138
Ltmp91:
	ldr	w17, [x21, #8]
	cmp	w17, #32
	b.ne	LBB0_139
Ltmp92:
	ldr	w17, [x21, #16]
	cmp	w17, #512
	b.ne	LBB0_140
Ltmp93:
	cbz	x19, LBB0_60
Ltmp94:
	ldr	w17, [x19, #16]
	cmp	w17, #1
	b.ne	LBB0_141
Ltmp95:
	ldr	w17, [x19, #8]
	cmp	x17, #512
	b.ne	LBB0_141
Ltmp96:
LBB0_60:
	ldr	x17, [x14, #40]
	cbnz	x17, LBB0_142
Ltmp97:
	ldr	w17, [x14, #8]
	cmp	w17, #1
	b.ne	LBB0_143
Ltmp98:
	ldr	w14, [x14, #12]
Ltmp99:
	cmp	w0, w14
	b.ne	LBB0_144
Ltmp100:
	cbz	x3, LBB0_145
Ltmp101:
	ldrb	w14, [x12, #20]
	cmp	w14, #2
	b.ne	LBB0_146
Ltmp102:
	ldrb	w14, [x12, #21]
	cmp	w14, #16
	b.ne	LBB0_146
Ltmp103:
	ldrh	w14, [x12, #22]
	cmp	w14, #1
	b.ne	LBB0_146
Ltmp104:
	ldr	w14, [x7]
	cmp	w14, #1
	b.ne	LBB0_147
Ltmp105:
	ldr	w14, [x7, #8]
	cmp	w14, #128
	b.ne	LBB0_148
Ltmp106:
	cbz	x16, LBB0_71
Ltmp107:
	ldr	w14, [x16, #8]
	cmp	w14, #1
	b.ne	LBB0_149
Ltmp108:
LBB0_71:
	ldr	x14, [x12, #40]
	cbnz	x14, LBB0_150
Ltmp109:
	ldr	w14, [x12, #8]
	cmp	w14, #1
	b.ne	LBB0_151
Ltmp110:
	ldr	w12, [x12, #12]
Ltmp111:
	cmp	w0, w12
	b.ne	LBB0_152
Ltmp112:
	cbz	x4, LBB0_153
Ltmp113:
	ldrb	w12, [x9, #20]
	cmp	w12, #2
	b.ne	LBB0_154
Ltmp114:
	ldrb	w12, [x9, #21]
	cmp	w12, #16
	b.ne	LBB0_154
Ltmp115:
	ldrh	w12, [x9, #22]
	cmp	w12, #1
	b.ne	LBB0_154
Ltmp116:
	ldr	w12, [x15]
	cmp	w12, #1
	b.ne	LBB0_155
Ltmp117:
	ldr	w12, [x15, #8]
	cmp	w12, #128
	b.ne	LBB0_156
Ltmp118:
	cbz	x13, LBB0_82
Ltmp119:
	ldr	w12, [x13, #8]
	cmp	w12, #1
	b.ne	LBB0_157
Ltmp120:
LBB0_82:
	ldr	x12, [x9, #40]
	cbnz	x12, LBB0_158
Ltmp121:
	ldr	w12, [x9, #8]
	cmp	w12, #1
	b.ne	LBB0_159
Ltmp122:
	ldr	w9, [x9, #12]
Ltmp123:
	cmp	w0, w9
	b.ne	LBB0_160
Ltmp124:
	cbz	x5, LBB0_161
Ltmp125:
	ldrb	w9, [x8, #20]
	cmp	w9, #2
	b.ne	LBB0_162
Ltmp126:
	ldrb	w9, [x8, #21]
	cmp	w9, #16
	b.ne	LBB0_162
Ltmp127:
	ldrh	w9, [x8, #22]
	cmp	w9, #1
	b.ne	LBB0_162
Ltmp128:
	ldr	w9, [x11]
	cmp	w9, #1
	b.ne	LBB0_163
Ltmp129:
	ldr	w9, [x11, #8]
	cmp	w9, #512
	b.ne	LBB0_164
Ltmp130:
	cbz	x10, LBB0_93
Ltmp131:
	ldr	w9, [x10, #8]
	cmp	w9, #1
	b.ne	LBB0_165
Ltmp132:
LBB0_93:
	ldr	x9, [x8, #40]
	cbnz	x9, LBB0_166
Ltmp133:
	ldr	w9, [x8, #8]
	cmp	w9, #1
	b.ne	LBB0_167
Ltmp134:
	ldr	w8, [x8, #12]
Ltmp135:
	cmp	w0, w8
	b.ne	LBB0_168
Ltmp136:
	cbz	x6, LBB0_169
Ltmp137:
	ldp	x29, x30, [sp, #64]
	ldp	x20, x19, [sp, #48]
Ltmp138:
	ldp	x22, x21, [sp, #32]
Ltmp139:
	ldp	x24, x23, [sp, #16]
Ltmp140:
	ldp	x26, x25, [sp], #80
	b	_qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_
Ltmp141:
LBB0_98:
Lloh0:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh1:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh2:
	ldr	x8, [x8]
Lloh3:
	adrp	x0, l_.str.3@PAGE
Ltmp142:
Lloh4:
	add	x0, x0, l_.str.3@PAGEOFF
	b	LBB0_104
Ltmp143:
LBB0_99:
Lloh5:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh6:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh7:
	ldr	x8, [x8]
Lloh8:
	adrp	x0, l_.str.4@PAGE
Ltmp144:
Lloh9:
	add	x0, x0, l_.str.4@PAGEOFF
	b	LBB0_104
Ltmp145:
LBB0_100:
Lloh10:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh11:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh12:
	ldr	x8, [x8]
Lloh13:
	adrp	x0, l_.str.5@PAGE
Ltmp146:
Lloh14:
	add	x0, x0, l_.str.5@PAGEOFF
	b	LBB0_104
Ltmp147:
LBB0_101:
Lloh15:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh16:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh17:
	ldr	x8, [x8]
Lloh18:
	adrp	x0, l_.str.6@PAGE
Ltmp148:
Lloh19:
	add	x0, x0, l_.str.6@PAGEOFF
	b	LBB0_104
Ltmp149:
LBB0_102:
Lloh20:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh21:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh22:
	ldr	x8, [x8]
Lloh23:
	adrp	x0, l_.str.7@PAGE
Ltmp150:
Lloh24:
	add	x0, x0, l_.str.7@PAGEOFF
	b	LBB0_104
Ltmp151:
LBB0_103:
Lloh25:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh26:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh27:
	ldr	x8, [x8]
Lloh28:
	adrp	x0, l_.str.8@PAGE
Ltmp152:
Lloh29:
	add	x0, x0, l_.str.8@PAGEOFF
Ltmp153:
LBB0_104:
	blr	x8
	mov	w0, #-1
	ldp	x29, x30, [sp, #64]
	ldp	x20, x19, [sp, #48]
	ldp	x22, x21, [sp, #32]
	ldp	x24, x23, [sp, #16]
	ldp	x26, x25, [sp], #80
	ret
Ltmp154:
LBB0_105:
Lloh30:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh31:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh32:
	ldr	x8, [x8]
Lloh33:
	adrp	x0, l_.str@PAGE
Ltmp155:
Lloh34:
	add	x0, x0, l_.str@PAGEOFF
	b	LBB0_104
Ltmp156:
LBB0_106:
Lloh35:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh36:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh37:
	ldr	x8, [x8]
Lloh38:
	adrp	x0, l_.str.1@PAGE
Ltmp157:
Lloh39:
	add	x0, x0, l_.str.1@PAGEOFF
	b	LBB0_104
Ltmp158:
LBB0_107:
Lloh40:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh41:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh42:
	ldr	x8, [x8]
Lloh43:
	adrp	x0, l_.str.2@PAGE
Ltmp159:
Lloh44:
	add	x0, x0, l_.str.2@PAGEOFF
	b	LBB0_104
Ltmp160:
LBB0_108:
Lloh45:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh46:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh47:
	ldr	x8, [x8]
Lloh48:
	adrp	x0, l_.str.9@PAGE
Ltmp161:
Lloh49:
	add	x0, x0, l_.str.9@PAGEOFF
	b	LBB0_104
Ltmp162:
LBB0_109:
Lloh50:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh51:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh52:
	ldr	x8, [x8]
Lloh53:
	adrp	x0, l_.str.10@PAGE
Ltmp163:
Lloh54:
	add	x0, x0, l_.str.10@PAGEOFF
	b	LBB0_104
Ltmp164:
LBB0_110:
Lloh55:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh56:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh57:
	ldr	x8, [x8]
Lloh58:
	adrp	x0, l_.str.11@PAGE
Ltmp165:
Lloh59:
	add	x0, x0, l_.str.11@PAGEOFF
	b	LBB0_104
Ltmp166:
LBB0_111:
Lloh60:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh61:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh62:
	ldr	x8, [x8]
Lloh63:
	adrp	x0, l_.str.12@PAGE
Ltmp167:
Lloh64:
	add	x0, x0, l_.str.12@PAGEOFF
	b	LBB0_104
Ltmp168:
LBB0_112:
Lloh65:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh66:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh67:
	ldr	x8, [x8]
Lloh68:
	adrp	x0, l_.str.13@PAGE
Ltmp169:
Lloh69:
	add	x0, x0, l_.str.13@PAGEOFF
	b	LBB0_104
Ltmp170:
LBB0_113:
Lloh70:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh71:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh72:
	ldr	x8, [x8]
Lloh73:
	adrp	x0, l_.str.14@PAGE
Ltmp171:
Lloh74:
	add	x0, x0, l_.str.14@PAGEOFF
	b	LBB0_104
Ltmp172:
LBB0_114:
Lloh75:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh76:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh77:
	ldr	x8, [x8]
Lloh78:
	adrp	x0, l_.str.15@PAGE
Ltmp173:
Lloh79:
	add	x0, x0, l_.str.15@PAGEOFF
	b	LBB0_104
Ltmp174:
LBB0_115:
Lloh80:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh81:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh82:
	ldr	x8, [x8]
Lloh83:
	adrp	x0, l_.str.16@PAGE
Ltmp175:
Lloh84:
	add	x0, x0, l_.str.16@PAGEOFF
	b	LBB0_104
Ltmp176:
LBB0_116:
Lloh85:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh86:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh87:
	ldr	x8, [x8]
Lloh88:
	adrp	x0, l_.str.17@PAGE
Ltmp177:
Lloh89:
	add	x0, x0, l_.str.17@PAGEOFF
	b	LBB0_104
Ltmp178:
LBB0_117:
Lloh90:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh91:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh92:
	ldr	x8, [x8]
Lloh93:
	adrp	x0, l_.str.18@PAGE
Ltmp179:
Lloh94:
	add	x0, x0, l_.str.18@PAGEOFF
	b	LBB0_104
Ltmp180:
LBB0_118:
Lloh95:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp181:
Lloh96:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh97:
	ldr	x8, [x8]
Lloh98:
	adrp	x0, l_.str.19@PAGE
Ltmp182:
Lloh99:
	add	x0, x0, l_.str.19@PAGEOFF
	b	LBB0_104
Ltmp183:
LBB0_119:
Lloh100:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp184:
Lloh101:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh102:
	ldr	x8, [x8]
Lloh103:
	adrp	x0, l_.str.20@PAGE
Ltmp185:
Lloh104:
	add	x0, x0, l_.str.20@PAGEOFF
	b	LBB0_104
Ltmp186:
LBB0_120:
Lloh105:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp187:
Lloh106:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh107:
	ldr	x8, [x8]
Lloh108:
	adrp	x0, l_.str.21@PAGE
Ltmp188:
Lloh109:
	add	x0, x0, l_.str.21@PAGEOFF
	b	LBB0_104
Ltmp189:
LBB0_121:
Lloh110:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp190:
Lloh111:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh112:
	ldr	x8, [x8]
Lloh113:
	adrp	x0, l_.str.22@PAGE
Ltmp191:
Lloh114:
	add	x0, x0, l_.str.22@PAGEOFF
	b	LBB0_104
Ltmp192:
LBB0_122:
Lloh115:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp193:
Lloh116:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh117:
	ldr	x8, [x8]
Lloh118:
	adrp	x0, l_.str.23@PAGE
Ltmp194:
Lloh119:
	add	x0, x0, l_.str.23@PAGEOFF
	b	LBB0_104
Ltmp195:
LBB0_123:
Lloh120:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp196:
Lloh121:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh122:
	ldr	x8, [x8]
Lloh123:
	adrp	x0, l_.str.24@PAGE
Ltmp197:
Lloh124:
	add	x0, x0, l_.str.24@PAGEOFF
	b	LBB0_104
Ltmp198:
LBB0_124:
Lloh125:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp199:
Lloh126:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh127:
	ldr	x8, [x8]
Lloh128:
	adrp	x0, l_.str.25@PAGE
Ltmp200:
Lloh129:
	add	x0, x0, l_.str.25@PAGEOFF
	b	LBB0_104
Ltmp201:
LBB0_125:
Lloh130:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp202:
Lloh131:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh132:
	ldr	x8, [x8]
Lloh133:
	adrp	x0, l_.str.26@PAGE
Ltmp203:
Lloh134:
	add	x0, x0, l_.str.26@PAGEOFF
	b	LBB0_104
Ltmp204:
LBB0_126:
Lloh135:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp205:
Lloh136:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh137:
	ldr	x8, [x8]
Lloh138:
	adrp	x0, l_.str.27@PAGE
Ltmp206:
Lloh139:
	add	x0, x0, l_.str.27@PAGEOFF
	b	LBB0_104
Ltmp207:
LBB0_127:
Lloh140:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp208:
Lloh141:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh142:
	ldr	x8, [x8]
Lloh143:
	adrp	x0, l_.str.28@PAGE
Ltmp209:
Lloh144:
	add	x0, x0, l_.str.28@PAGEOFF
	b	LBB0_104
Ltmp210:
LBB0_128:
Lloh145:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp211:
Lloh146:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh147:
	ldr	x8, [x8]
Lloh148:
	adrp	x0, l_.str.29@PAGE
Ltmp212:
Lloh149:
	add	x0, x0, l_.str.29@PAGEOFF
	b	LBB0_104
Ltmp213:
LBB0_129:
Lloh150:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp214:
Lloh151:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh152:
	ldr	x8, [x8]
Lloh153:
	adrp	x0, l_.str.30@PAGE
Ltmp215:
Lloh154:
	add	x0, x0, l_.str.30@PAGEOFF
	b	LBB0_104
Ltmp216:
LBB0_130:
Lloh155:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp217:
Lloh156:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh157:
	ldr	x8, [x8]
Lloh158:
	adrp	x0, l_.str.31@PAGE
Ltmp218:
Lloh159:
	add	x0, x0, l_.str.31@PAGEOFF
	b	LBB0_104
Ltmp219:
LBB0_131:
Lloh160:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp220:
Lloh161:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh162:
	ldr	x8, [x8]
Lloh163:
	adrp	x0, l_.str.32@PAGE
Ltmp221:
Lloh164:
	add	x0, x0, l_.str.32@PAGEOFF
	b	LBB0_104
Ltmp222:
LBB0_132:
Lloh165:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp223:
Lloh166:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh167:
	ldr	x8, [x8]
Lloh168:
	adrp	x0, l_.str.33@PAGE
Ltmp224:
Lloh169:
	add	x0, x0, l_.str.33@PAGEOFF
	b	LBB0_104
Ltmp225:
LBB0_133:
Lloh170:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp226:
Lloh171:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh172:
	ldr	x8, [x8]
Lloh173:
	adrp	x0, l_.str.34@PAGE
Ltmp227:
Lloh174:
	add	x0, x0, l_.str.34@PAGEOFF
	b	LBB0_104
Ltmp228:
LBB0_134:
Lloh175:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp229:
Lloh176:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh177:
	ldr	x8, [x8]
Lloh178:
	adrp	x0, l_.str.35@PAGE
Ltmp230:
Lloh179:
	add	x0, x0, l_.str.35@PAGEOFF
	b	LBB0_104
Ltmp231:
LBB0_135:
Lloh180:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp232:
Lloh181:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh182:
	ldr	x8, [x8]
Lloh183:
	adrp	x0, l_.str.36@PAGE
Ltmp233:
Lloh184:
	add	x0, x0, l_.str.36@PAGEOFF
	b	LBB0_104
Ltmp234:
LBB0_136:
Lloh185:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp235:
Lloh186:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh187:
	ldr	x8, [x8]
Lloh188:
	adrp	x0, l_.str.37@PAGE
Ltmp236:
Lloh189:
	add	x0, x0, l_.str.37@PAGEOFF
	b	LBB0_104
Ltmp237:
LBB0_137:
Lloh190:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp238:
Lloh191:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh192:
	ldr	x8, [x8]
Lloh193:
	adrp	x0, l_.str.38@PAGE
Ltmp239:
Lloh194:
	add	x0, x0, l_.str.38@PAGEOFF
	b	LBB0_104
Ltmp240:
LBB0_138:
Lloh195:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp241:
Lloh196:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh197:
	ldr	x8, [x8]
Lloh198:
	adrp	x0, l_.str.39@PAGE
Ltmp242:
Lloh199:
	add	x0, x0, l_.str.39@PAGEOFF
	b	LBB0_104
Ltmp243:
LBB0_139:
Lloh200:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp244:
Lloh201:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh202:
	ldr	x8, [x8]
Lloh203:
	adrp	x0, l_.str.40@PAGE
Ltmp245:
Lloh204:
	add	x0, x0, l_.str.40@PAGEOFF
	b	LBB0_104
Ltmp246:
LBB0_140:
Lloh205:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp247:
Lloh206:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh207:
	ldr	x8, [x8]
Lloh208:
	adrp	x0, l_.str.41@PAGE
Ltmp248:
Lloh209:
	add	x0, x0, l_.str.41@PAGEOFF
	b	LBB0_104
Ltmp249:
LBB0_141:
Lloh210:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp250:
Lloh211:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh212:
	ldr	x8, [x8]
Lloh213:
	adrp	x0, l_.str.42@PAGE
Ltmp251:
Lloh214:
	add	x0, x0, l_.str.42@PAGEOFF
	b	LBB0_104
Ltmp252:
LBB0_142:
Lloh215:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp253:
Lloh216:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh217:
	ldr	x8, [x8]
Lloh218:
	adrp	x0, l_.str.43@PAGE
Ltmp254:
Lloh219:
	add	x0, x0, l_.str.43@PAGEOFF
	b	LBB0_104
Ltmp255:
LBB0_143:
Lloh220:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp256:
Lloh221:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh222:
	ldr	x8, [x8]
Lloh223:
	adrp	x0, l_.str.44@PAGE
Ltmp257:
Lloh224:
	add	x0, x0, l_.str.44@PAGEOFF
	b	LBB0_104
Ltmp258:
LBB0_144:
Lloh225:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp259:
Lloh226:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh227:
	ldr	x8, [x8]
Lloh228:
	adrp	x0, l_.str.45@PAGE
Ltmp260:
Lloh229:
	add	x0, x0, l_.str.45@PAGEOFF
	b	LBB0_104
Ltmp261:
LBB0_145:
Lloh230:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp262:
Lloh231:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh232:
	ldr	x8, [x8]
Lloh233:
	adrp	x0, l_.str.46@PAGE
Ltmp263:
Lloh234:
	add	x0, x0, l_.str.46@PAGEOFF
	b	LBB0_104
Ltmp264:
LBB0_146:
Lloh235:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp265:
Lloh236:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh237:
	ldr	x8, [x8]
Lloh238:
	adrp	x0, l_.str.47@PAGE
Ltmp266:
Lloh239:
	add	x0, x0, l_.str.47@PAGEOFF
	b	LBB0_104
Ltmp267:
LBB0_147:
Lloh240:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp268:
Lloh241:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh242:
	ldr	x8, [x8]
Lloh243:
	adrp	x0, l_.str.48@PAGE
Ltmp269:
Lloh244:
	add	x0, x0, l_.str.48@PAGEOFF
	b	LBB0_104
Ltmp270:
LBB0_148:
Lloh245:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp271:
Lloh246:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh247:
	ldr	x8, [x8]
Lloh248:
	adrp	x0, l_.str.49@PAGE
Ltmp272:
Lloh249:
	add	x0, x0, l_.str.49@PAGEOFF
	b	LBB0_104
Ltmp273:
LBB0_149:
Lloh250:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp274:
Lloh251:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh252:
	ldr	x8, [x8]
Lloh253:
	adrp	x0, l_.str.50@PAGE
Ltmp275:
Lloh254:
	add	x0, x0, l_.str.50@PAGEOFF
	b	LBB0_104
Ltmp276:
LBB0_150:
Lloh255:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp277:
Lloh256:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh257:
	ldr	x8, [x8]
Lloh258:
	adrp	x0, l_.str.51@PAGE
Ltmp278:
Lloh259:
	add	x0, x0, l_.str.51@PAGEOFF
	b	LBB0_104
Ltmp279:
LBB0_151:
Lloh260:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp280:
Lloh261:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh262:
	ldr	x8, [x8]
Lloh263:
	adrp	x0, l_.str.52@PAGE
Ltmp281:
Lloh264:
	add	x0, x0, l_.str.52@PAGEOFF
	b	LBB0_104
Ltmp282:
LBB0_152:
Lloh265:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp283:
Lloh266:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh267:
	ldr	x8, [x8]
Lloh268:
	adrp	x0, l_.str.53@PAGE
Ltmp284:
Lloh269:
	add	x0, x0, l_.str.53@PAGEOFF
	b	LBB0_104
Ltmp285:
LBB0_153:
Lloh270:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp286:
Lloh271:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh272:
	ldr	x8, [x8]
Lloh273:
	adrp	x0, l_.str.54@PAGE
Ltmp287:
Lloh274:
	add	x0, x0, l_.str.54@PAGEOFF
	b	LBB0_104
Ltmp288:
LBB0_154:
Lloh275:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp289:
Lloh276:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh277:
	ldr	x8, [x8]
Lloh278:
	adrp	x0, l_.str.55@PAGE
Ltmp290:
Lloh279:
	add	x0, x0, l_.str.55@PAGEOFF
	b	LBB0_104
Ltmp291:
LBB0_155:
Lloh280:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp292:
Lloh281:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh282:
	ldr	x8, [x8]
Lloh283:
	adrp	x0, l_.str.56@PAGE
Ltmp293:
Lloh284:
	add	x0, x0, l_.str.56@PAGEOFF
	b	LBB0_104
Ltmp294:
LBB0_156:
Lloh285:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp295:
Lloh286:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh287:
	ldr	x8, [x8]
Lloh288:
	adrp	x0, l_.str.57@PAGE
Ltmp296:
Lloh289:
	add	x0, x0, l_.str.57@PAGEOFF
	b	LBB0_104
Ltmp297:
LBB0_157:
Lloh290:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp298:
Lloh291:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh292:
	ldr	x8, [x8]
Lloh293:
	adrp	x0, l_.str.58@PAGE
Ltmp299:
Lloh294:
	add	x0, x0, l_.str.58@PAGEOFF
	b	LBB0_104
Ltmp300:
LBB0_158:
Lloh295:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp301:
Lloh296:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh297:
	ldr	x8, [x8]
Lloh298:
	adrp	x0, l_.str.59@PAGE
Ltmp302:
Lloh299:
	add	x0, x0, l_.str.59@PAGEOFF
	b	LBB0_104
Ltmp303:
LBB0_159:
Lloh300:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp304:
Lloh301:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh302:
	ldr	x8, [x8]
Lloh303:
	adrp	x0, l_.str.60@PAGE
Ltmp305:
Lloh304:
	add	x0, x0, l_.str.60@PAGEOFF
	b	LBB0_104
Ltmp306:
LBB0_160:
Lloh305:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp307:
Lloh306:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh307:
	ldr	x8, [x8]
Lloh308:
	adrp	x0, l_.str.61@PAGE
Ltmp308:
Lloh309:
	add	x0, x0, l_.str.61@PAGEOFF
	b	LBB0_104
Ltmp309:
LBB0_161:
Lloh310:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp310:
Lloh311:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh312:
	ldr	x8, [x8]
Lloh313:
	adrp	x0, l_.str.62@PAGE
Ltmp311:
Lloh314:
	add	x0, x0, l_.str.62@PAGEOFF
	b	LBB0_104
Ltmp312:
LBB0_162:
Lloh315:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp313:
Lloh316:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh317:
	ldr	x8, [x8]
Lloh318:
	adrp	x0, l_.str.63@PAGE
Ltmp314:
Lloh319:
	add	x0, x0, l_.str.63@PAGEOFF
	b	LBB0_104
Ltmp315:
LBB0_163:
Lloh320:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp316:
Lloh321:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh322:
	ldr	x8, [x8]
Lloh323:
	adrp	x0, l_.str.64@PAGE
Ltmp317:
Lloh324:
	add	x0, x0, l_.str.64@PAGEOFF
	b	LBB0_104
Ltmp318:
LBB0_164:
Lloh325:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp319:
Lloh326:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh327:
	ldr	x8, [x8]
Lloh328:
	adrp	x0, l_.str.65@PAGE
Ltmp320:
Lloh329:
	add	x0, x0, l_.str.65@PAGEOFF
	b	LBB0_104
Ltmp321:
LBB0_165:
Lloh330:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp322:
Lloh331:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh332:
	ldr	x8, [x8]
Lloh333:
	adrp	x0, l_.str.66@PAGE
Ltmp323:
Lloh334:
	add	x0, x0, l_.str.66@PAGEOFF
	b	LBB0_104
Ltmp324:
LBB0_166:
Lloh335:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp325:
Lloh336:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh337:
	ldr	x8, [x8]
Lloh338:
	adrp	x0, l_.str.67@PAGE
Ltmp326:
Lloh339:
	add	x0, x0, l_.str.67@PAGEOFF
	b	LBB0_104
Ltmp327:
LBB0_167:
Lloh340:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Ltmp328:
Lloh341:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh342:
	ldr	x8, [x8]
Lloh343:
	adrp	x0, l_.str.68@PAGE
Ltmp329:
Lloh344:
	add	x0, x0, l_.str.68@PAGEOFF
	b	LBB0_104
Ltmp330:
LBB0_168:
Lloh345:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh346:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh347:
	ldr	x8, [x8]
Lloh348:
	adrp	x0, l_.str.69@PAGE
Ltmp331:
Lloh349:
	add	x0, x0, l_.str.69@PAGEOFF
	b	LBB0_104
Ltmp332:
LBB0_169:
Lloh350:
	adrp	x8, ___TVMAPISetLastError@GOTPAGE
Lloh351:
	ldr	x8, [x8, ___TVMAPISetLastError@GOTPAGEOFF]
Lloh352:
	ldr	x8, [x8]
Lloh353:
	adrp	x0, l_.str.70@PAGE
Ltmp333:
Lloh354:
	add	x0, x0, l_.str.70@PAGEOFF
	b	LBB0_104
Ltmp334:
	.loh AdrpAdd	Lloh3, Lloh4
	.loh AdrpLdrGotLdr	Lloh0, Lloh1, Lloh2
	.loh AdrpAdd	Lloh8, Lloh9
	.loh AdrpLdrGotLdr	Lloh5, Lloh6, Lloh7
	.loh AdrpAdd	Lloh13, Lloh14
	.loh AdrpLdrGotLdr	Lloh10, Lloh11, Lloh12
	.loh AdrpAdd	Lloh18, Lloh19
	.loh AdrpLdrGotLdr	Lloh15, Lloh16, Lloh17
	.loh AdrpAdd	Lloh23, Lloh24
	.loh AdrpLdrGotLdr	Lloh20, Lloh21, Lloh22
	.loh AdrpAdd	Lloh28, Lloh29
	.loh AdrpLdrGotLdr	Lloh25, Lloh26, Lloh27
	.loh AdrpAdd	Lloh33, Lloh34
	.loh AdrpLdrGotLdr	Lloh30, Lloh31, Lloh32
	.loh AdrpAdd	Lloh38, Lloh39
	.loh AdrpLdrGotLdr	Lloh35, Lloh36, Lloh37
	.loh AdrpAdd	Lloh43, Lloh44
	.loh AdrpLdrGotLdr	Lloh40, Lloh41, Lloh42
	.loh AdrpAdd	Lloh48, Lloh49
	.loh AdrpLdrGotLdr	Lloh45, Lloh46, Lloh47
	.loh AdrpAdd	Lloh53, Lloh54
	.loh AdrpLdrGotLdr	Lloh50, Lloh51, Lloh52
	.loh AdrpAdd	Lloh58, Lloh59
	.loh AdrpLdrGotLdr	Lloh55, Lloh56, Lloh57
	.loh AdrpAdd	Lloh63, Lloh64
	.loh AdrpLdrGotLdr	Lloh60, Lloh61, Lloh62
	.loh AdrpAdd	Lloh68, Lloh69
	.loh AdrpLdrGotLdr	Lloh65, Lloh66, Lloh67
	.loh AdrpAdd	Lloh73, Lloh74
	.loh AdrpLdrGotLdr	Lloh70, Lloh71, Lloh72
	.loh AdrpAdd	Lloh78, Lloh79
	.loh AdrpLdrGotLdr	Lloh75, Lloh76, Lloh77
	.loh AdrpAdd	Lloh83, Lloh84
	.loh AdrpLdrGotLdr	Lloh80, Lloh81, Lloh82
	.loh AdrpAdd	Lloh88, Lloh89
	.loh AdrpLdrGotLdr	Lloh85, Lloh86, Lloh87
	.loh AdrpAdd	Lloh93, Lloh94
	.loh AdrpLdrGotLdr	Lloh90, Lloh91, Lloh92
	.loh AdrpAdd	Lloh98, Lloh99
	.loh AdrpLdrGotLdr	Lloh95, Lloh96, Lloh97
	.loh AdrpAdd	Lloh103, Lloh104
	.loh AdrpLdrGotLdr	Lloh100, Lloh101, Lloh102
	.loh AdrpAdd	Lloh108, Lloh109
	.loh AdrpLdrGotLdr	Lloh105, Lloh106, Lloh107
	.loh AdrpAdd	Lloh113, Lloh114
	.loh AdrpLdrGotLdr	Lloh110, Lloh111, Lloh112
	.loh AdrpAdd	Lloh118, Lloh119
	.loh AdrpLdrGotLdr	Lloh115, Lloh116, Lloh117
	.loh AdrpAdd	Lloh123, Lloh124
	.loh AdrpLdrGotLdr	Lloh120, Lloh121, Lloh122
	.loh AdrpAdd	Lloh128, Lloh129
	.loh AdrpLdrGotLdr	Lloh125, Lloh126, Lloh127
	.loh AdrpAdd	Lloh133, Lloh134
	.loh AdrpLdrGotLdr	Lloh130, Lloh131, Lloh132
	.loh AdrpAdd	Lloh138, Lloh139
	.loh AdrpLdrGotLdr	Lloh135, Lloh136, Lloh137
	.loh AdrpAdd	Lloh143, Lloh144
	.loh AdrpLdrGotLdr	Lloh140, Lloh141, Lloh142
	.loh AdrpAdd	Lloh148, Lloh149
	.loh AdrpLdrGotLdr	Lloh145, Lloh146, Lloh147
	.loh AdrpAdd	Lloh153, Lloh154
	.loh AdrpLdrGotLdr	Lloh150, Lloh151, Lloh152
	.loh AdrpAdd	Lloh158, Lloh159
	.loh AdrpLdrGotLdr	Lloh155, Lloh156, Lloh157
	.loh AdrpAdd	Lloh163, Lloh164
	.loh AdrpLdrGotLdr	Lloh160, Lloh161, Lloh162
	.loh AdrpAdd	Lloh168, Lloh169
	.loh AdrpLdrGotLdr	Lloh165, Lloh166, Lloh167
	.loh AdrpAdd	Lloh173, Lloh174
	.loh AdrpLdrGotLdr	Lloh170, Lloh171, Lloh172
	.loh AdrpAdd	Lloh178, Lloh179
	.loh AdrpLdrGotLdr	Lloh175, Lloh176, Lloh177
	.loh AdrpAdd	Lloh183, Lloh184
	.loh AdrpLdrGotLdr	Lloh180, Lloh181, Lloh182
	.loh AdrpAdd	Lloh188, Lloh189
	.loh AdrpLdrGotLdr	Lloh185, Lloh186, Lloh187
	.loh AdrpAdd	Lloh193, Lloh194
	.loh AdrpLdrGotLdr	Lloh190, Lloh191, Lloh192
	.loh AdrpAdd	Lloh198, Lloh199
	.loh AdrpLdrGotLdr	Lloh195, Lloh196, Lloh197
	.loh AdrpAdd	Lloh203, Lloh204
	.loh AdrpLdrGotLdr	Lloh200, Lloh201, Lloh202
	.loh AdrpAdd	Lloh208, Lloh209
	.loh AdrpLdrGotLdr	Lloh205, Lloh206, Lloh207
	.loh AdrpAdd	Lloh213, Lloh214
	.loh AdrpLdrGotLdr	Lloh210, Lloh211, Lloh212
	.loh AdrpAdd	Lloh218, Lloh219
	.loh AdrpLdrGotLdr	Lloh215, Lloh216, Lloh217
	.loh AdrpAdd	Lloh223, Lloh224
	.loh AdrpLdrGotLdr	Lloh220, Lloh221, Lloh222
	.loh AdrpAdd	Lloh228, Lloh229
	.loh AdrpLdrGotLdr	Lloh225, Lloh226, Lloh227
	.loh AdrpAdd	Lloh233, Lloh234
	.loh AdrpLdrGotLdr	Lloh230, Lloh231, Lloh232
	.loh AdrpAdd	Lloh238, Lloh239
	.loh AdrpLdrGotLdr	Lloh235, Lloh236, Lloh237
	.loh AdrpAdd	Lloh243, Lloh244
	.loh AdrpLdrGotLdr	Lloh240, Lloh241, Lloh242
	.loh AdrpAdd	Lloh248, Lloh249
	.loh AdrpLdrGotLdr	Lloh245, Lloh246, Lloh247
	.loh AdrpAdd	Lloh253, Lloh254
	.loh AdrpLdrGotLdr	Lloh250, Lloh251, Lloh252
	.loh AdrpAdd	Lloh258, Lloh259
	.loh AdrpLdrGotLdr	Lloh255, Lloh256, Lloh257
	.loh AdrpAdd	Lloh263, Lloh264
	.loh AdrpLdrGotLdr	Lloh260, Lloh261, Lloh262
	.loh AdrpAdd	Lloh268, Lloh269
	.loh AdrpLdrGotLdr	Lloh265, Lloh266, Lloh267
	.loh AdrpAdd	Lloh273, Lloh274
	.loh AdrpLdrGotLdr	Lloh270, Lloh271, Lloh272
	.loh AdrpAdd	Lloh278, Lloh279
	.loh AdrpLdrGotLdr	Lloh275, Lloh276, Lloh277
	.loh AdrpAdd	Lloh283, Lloh284
	.loh AdrpLdrGotLdr	Lloh280, Lloh281, Lloh282
	.loh AdrpAdd	Lloh288, Lloh289
	.loh AdrpLdrGotLdr	Lloh285, Lloh286, Lloh287
	.loh AdrpAdd	Lloh293, Lloh294
	.loh AdrpLdrGotLdr	Lloh290, Lloh291, Lloh292
	.loh AdrpAdd	Lloh298, Lloh299
	.loh AdrpLdrGotLdr	Lloh295, Lloh296, Lloh297
	.loh AdrpAdd	Lloh303, Lloh304
	.loh AdrpLdrGotLdr	Lloh300, Lloh301, Lloh302
	.loh AdrpAdd	Lloh308, Lloh309
	.loh AdrpLdrGotLdr	Lloh305, Lloh306, Lloh307
	.loh AdrpAdd	Lloh313, Lloh314
	.loh AdrpLdrGotLdr	Lloh310, Lloh311, Lloh312
	.loh AdrpAdd	Lloh318, Lloh319
	.loh AdrpLdrGotLdr	Lloh315, Lloh316, Lloh317
	.loh AdrpAdd	Lloh323, Lloh324
	.loh AdrpLdrGotLdr	Lloh320, Lloh321, Lloh322
	.loh AdrpAdd	Lloh328, Lloh329
	.loh AdrpLdrGotLdr	Lloh325, Lloh326, Lloh327
	.loh AdrpAdd	Lloh333, Lloh334
	.loh AdrpLdrGotLdr	Lloh330, Lloh331, Lloh332
	.loh AdrpAdd	Lloh338, Lloh339
	.loh AdrpLdrGotLdr	Lloh335, Lloh336, Lloh337
	.loh AdrpAdd	Lloh343, Lloh344
	.loh AdrpLdrGotLdr	Lloh340, Lloh341, Lloh342
	.loh AdrpAdd	Lloh348, Lloh349
	.loh AdrpLdrGotLdr	Lloh345, Lloh346, Lloh347
	.loh AdrpAdd	Lloh353, Lloh354
	.loh AdrpLdrGotLdr	Lloh350, Lloh351, Lloh352
Lfunc_end0:
	.cfi_endproc

	.p2align	2
_qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_:
Lfunc_begin1:
	.loc	1 0 0
	.cfi_startproc
	sub	sp, sp, #480
	stp	d15, d14, [sp, #320]
	stp	d13, d12, [sp, #336]
	stp	d11, d10, [sp, #352]
	stp	d9, d8, [sp, #368]
	stp	x28, x27, [sp, #384]
	stp	x26, x25, [sp, #400]
	stp	x24, x23, [sp, #416]
	stp	x22, x21, [sp, #432]
	stp	x20, x19, [sp, #448]
	stp	x29, x30, [sp, #464]
	.cfi_def_cfa_offset 480
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	.cfi_offset w27, -88
	.cfi_offset w28, -96
	.cfi_offset b8, -104
	.cfi_offset b9, -112
	.cfi_offset b10, -120
	.cfi_offset b11, -128
	.cfi_offset b12, -136
	.cfi_offset b13, -144
	.cfi_offset b14, -152
	.cfi_offset b15, -160
	mov	x20, x6
Ltmp335:
	mov	x26, x5
Ltmp336:
	mov	x22, x4
Ltmp337:
	mov	x23, x3
Ltmp338:
	mov	x24, x2
Ltmp339:
	mov	x25, x1
Ltmp340:
	mov	x19, x0
Ltmp341:
Lloh355:
	adrp	x27, ___TVMBackendAllocWorkspace@GOTPAGE
Lloh356:
	ldr	x27, [x27, ___TVMBackendAllocWorkspace@GOTPAGEOFF]
	ldr	x8, [x27]
	mov	w0, #1
	mov	x1, x19
	mov	w2, #2048
	mov	w3, #2
	mov	w4, #16
	blr	x8
Ltmp342:
	cbnz	x0, LBB1_3
Ltmp343:
LBB1_1:
	mov	w0, #-1
Ltmp344:
LBB1_2:
	ldp	x29, x30, [sp, #464]
	ldp	x20, x19, [sp, #448]
Ltmp345:
	ldp	x22, x21, [sp, #432]
Ltmp346:
	ldp	x24, x23, [sp, #416]
Ltmp347:
	ldp	x26, x25, [sp, #400]
Ltmp348:
	ldp	x28, x27, [sp, #384]
	ldp	d9, d8, [sp, #368]
	ldp	d11, d10, [sp, #352]
	ldp	d13, d12, [sp, #336]
	ldp	d15, d14, [sp, #320]
	add	sp, sp, #480
	ret
Ltmp349:
LBB1_3:
	str	x0, [sp, #8]
Ltmp350:
	ldr	x8, [x27]
	mov	w0, #1
	mov	x1, x19
	mov	w2, #1024
	mov	w3, #2
	mov	w4, #16
	blr	x8
Ltmp351:
	cbz	x0, LBB1_1
Ltmp352:
	mov	x21, x0
Ltmp353:
	ldr	x27, [sp, #8]
	mov	x0, x27
	mov	w1, #2048
	bl	_bzero
	mov	x8, #0
	mov	x9, #0
	add	x10, x24, #128
	add	x11, x23, #16
	movi.16b	v17, #15
	add	x12, x27, #32
Ltmp354:
LBB1_5:
	lsr	x13, x8, #9
	add	x13, x11, x13, lsl #10
	add	x14, x25, x9, lsl #8
	ldp	q0, q1, [x14]
	stp	q1, q0, [sp, #256]
	lsl	x15, x9, #1
	add	x16, x22, x15
	ldp	q0, q1, [x14, #32]
	str	q1, [sp, #304]
	add	x17, x26, x15
	ldr	q1, [x14, #64]
	stp	q1, q0, [sp, #224]
	ldp	q0, q1, [x14, #80]
	stp	q1, q0, [sp, #192]
	ldp	q0, q1, [x14, #112]
	stp	q1, q0, [sp, #160]
	ldp	q0, q1, [x14, #144]
	stp	q1, q0, [sp, #128]
	ldp	q0, q1, [x14, #176]
	stp	q1, q0, [sp, #96]
	ldr	q1, [x14, #208]
	ld1r.8h	{ v0 }, [x16]
	stp	q0, q1, [sp, #64]
	ldp	q1, q0, [x14, #224]
	stp	q0, q1, [sp, #32]
	mov	x14, #-16
	mov	x15, x12
	ld1r.8h	{ v0 }, [x17]
	str	q0, [sp, #16]
	mov	x16, x10
Ltmp355:
LBB1_6:
	ldp	q1, q28, [x16, #-128]
	ushr.16b	v27, v1, #4
	and.16b	v1, v1, v17
	ldp	q7, q2, [sp, #256]
	tbl.16b	v1, { v2 }, v1
	ushr.16b	v30, v28, #4
	tbl.16b	v27, { v2 }, v27
	and.16b	v28, v28, v17
	tbl.16b	v31, { v7 }, v28
	saddl.8h	v8, v31, v1
	ldp	q28, q0, [x16, #-96]
	str	q0, [sp, #288]
	saddl2.8h	v1, v31, v1
	and.16b	v31, v28, v17
	ldp	q18, q16, [sp, #224]
	tbl.16b	v31, { v16 }, v31
	and.16b	v9, v0, v17
	ldr	q0, [sp, #304]
	tbl.16b	v9, { v0 }, v9
	saddw.8h	v8, v8, v31
	saddw.8h	v10, v8, v9
	saddw2.8h	v1, v1, v31
	ldp	q31, q8, [x16, #-64]
	and.16b	v11, v31, v17
	tbl.16b	v11, { v18 }, v11
	saddw2.8h	v1, v1, v9
	and.16b	v9, v8, v17
	ldp	q20, q19, [sp, #192]
	tbl.16b	v12, { v19 }, v9
	saddw.8h	v10, v10, v11
	saddw2.8h	v1, v1, v11
	saddw.8h	v11, v10, v12
	ldp	q9, q10, [x16, #-32]
	and.16b	v13, v9, v17
	tbl.16b	v13, { v20 }, v13
	and.16b	v14, v10, v17
	ldp	q22, q21, [sp, #160]
	tbl.16b	v14, { v21 }, v14
	saddw2.8h	v1, v1, v12
	saddw.8h	v11, v11, v13
	saddw.8h	v15, v11, v14
	saddw2.8h	v1, v1, v13
	ldp	q11, q12, [x16]
	saddw2.8h	v1, v1, v14
	and.16b	v13, v11, v17
	tbl.16b	v13, { v22 }, v13
	and.16b	v14, v12, v17
	ldp	q25, q24, [sp, #128]
	tbl.16b	v2, { v24 }, v14
	saddw.8h	v14, v15, v13
	saddw.8h	v15, v14, v2
	saddw2.8h	v1, v1, v13
	ldp	q13, q14, [x16, #32]
	and.16b	v3, v13, v17
	tbl.16b	v3, { v25 }, v3
	saddw2.8h	v1, v1, v2
	and.16b	v2, v14, v17
	ldp	q23, q26, [sp, #96]
	tbl.16b	v2, { v26 }, v2
	saddw.8h	v4, v15, v3
	saddw2.8h	v3, v1, v3
	ldp	q15, q1, [x16, #64]
	saddw.8h	v4, v4, v2
	and.16b	v5, v15, v17
	tbl.16b	v5, { v23 }, v5
	and.16b	v6, v1, v17
	ldr	q0, [sp, #80]
	tbl.16b	v6, { v0 }, v6
	saddw2.8h	v2, v3, v2
	saddw.8h	v3, v4, v5
	saddw.8h	v3, v3, v6
	saddw2.8h	v2, v2, v5
	ldp	q4, q5, [x16, #96]
	saddw2.8h	v2, v2, v6
	and.16b	v6, v4, v17
	ldr	q29, [sp, #48]
	tbl.16b	v6, { v29 }, v6
	saddw.8h	v3, v3, v6
	saddw2.8h	v2, v2, v6
	and.16b	v6, v5, v17
	tbl.16b	v30, { v7 }, v30
	ldr	q7, [sp, #32]
	tbl.16b	v6, { v7 }, v6
	saddw.8h	v3, v3, v6
	saddw2.8h	v2, v2, v6
	saddl2.8h	v6, v30, v27
	saddl.8h	v27, v30, v27
	ushr.16b	v28, v28, #4
	tbl.16b	v28, { v16 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ldr	q16, [sp, #288]
	ushr.16b	v28, v16, #4
	ldr	q16, [sp, #304]
	tbl.16b	v28, { v16 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v31, #4
	tbl.16b	v28, { v18 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v8, #4
	tbl.16b	v28, { v19 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v9, #4
	tbl.16b	v28, { v20 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v10, #4
	tbl.16b	v28, { v21 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v11, #4
	tbl.16b	v28, { v22 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v12, #4
	tbl.16b	v28, { v24 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v13, #4
	tbl.16b	v28, { v25 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v14, #4
	tbl.16b	v28, { v26 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v28, v15, #4
	tbl.16b	v28, { v23 }, v28
	saddw2.8h	v6, v6, v28
	saddw.8h	v27, v27, v28
	ushr.16b	v1, v1, #4
	tbl.16b	v1, { v0 }, v1
	ushr.16b	v4, v4, #4
	ushr.16b	v5, v5, #4
	tbl.16b	v4, { v29 }, v4
	tbl.16b	v5, { v7 }, v5
	saddw2.8h	v6, v6, v1
	saddw2.8h	v6, v6, v4
	saddw.8h	v1, v27, v1
	saddw.8h	v1, v1, v4
	saddw2.8h	v4, v6, v5
	saddw.8h	v1, v1, v5
	scvtf.8h	v3, v3
	scvtf.8h	v2, v2
	ldr	q6, [sp, #16]
	mov.16b	v5, v6
	scvtf.8h	v1, v1
	ldr	q0, [sp, #64]
	fmla.8h	v5, v0, v3
	mov.16b	v3, v6
	fmla.8h	v3, v0, v1
	ldur	q1, [x13, #-16]
	ldp	q6, q27, [x15, #-32]
	fmul.8h	v2, v0, v2
	fmla.8h	v6, v1, v5
	ldr	q5, [x13], #32
	fmla.8h	v27, v1, v2
	ldp	q1, q2, [x15]
	fmla.8h	v1, v5, v3
	scvtf.8h	v3, v4
	fmul.8h	v3, v0, v3
	fmla.8h	v2, v5, v3
	stp	q6, q27, [x15, #-32]
	stp	q1, q2, [x15], #64
	add	x14, x14, #16
	add	x16, x16, #256
	cmp	x14, #496
	b.lo	LBB1_6
Ltmp356:
	add	x9, x9, #1
Ltmp357:
	add	x10, x10, #2, lsl #12
	add	x8, x8, #128
	cmp	x9, #128
	b.ne	LBB1_5
Ltmp358:
	mov	x8, #0
	ldr	x9, [sp, #8]
Ltmp359:
	add	x9, x9, #64
	movi.4s	v0, #63, lsl #24
Ltmp360:
LBB1_9:
	add	x10, x21, x8
	ldp	q1, q2, [x9, #-64]
	fcvtl	v3.4s, v1.4h
	fcvtl2	v1.4s, v1.8h
	fcvtl	v4.4s, v2.4h
	fcvtl2	v2.4s, v2.8h
	fmla.4s	v2, v0, v1
	fmla.4s	v4, v0, v3
	fcvtn	v1.4h, v4.4s
	fcvtn2	v1.8h, v2.4s
	ldp	q2, q3, [x9, #-32]
	fcvtl	v4.4s, v2.4h
	fcvtl2	v2.4s, v2.8h
	fcvtl	v5.4s, v3.4h
	fcvtl2	v3.4s, v3.8h
	fmla.4s	v3, v0, v2
	fmla.4s	v5, v0, v4
	fcvtn	v2.4h, v5.4s
	fcvtn2	v2.8h, v3.4s
	stp	q1, q2, [x10]
	ldp	q1, q2, [x9]
	fcvtl	v3.4s, v1.4h
	fcvtl2	v1.4s, v1.8h
	fcvtl	v4.4s, v2.4h
	fcvtl2	v2.4s, v2.8h
	fmla.4s	v2, v0, v1
	fmla.4s	v4, v0, v3
	fcvtn	v1.4h, v4.4s
	fcvtn2	v1.8h, v2.4s
	ldp	q2, q3, [x9, #32]
	fcvtl2	v4.4s, v2.8h
	fcvtl2	v5.4s, v3.8h
	fmla.4s	v5, v0, v4
	fcvtl	v2.4s, v2.4h
	fcvtl	v3.4s, v3.4h
	fmla.4s	v3, v0, v2
	fcvtn	v2.4h, v3.4s
	fcvtn2	v2.8h, v5.4s
	stp	q1, q2, [x10, #32]
	add	x8, x8, #64
	add	x9, x9, #128
	cmp	x8, #1024
	b.ne	LBB1_9
Ltmp361:
	mov	x8, #0
	add	x9, x20, #32
Ltmp362:
LBB1_11:
	add	x10, x21, x8
	add	x11, x9, x8
	ldp	q0, q1, [x10]
	stp	q0, q1, [x11, #-32]
	ldp	q0, q1, [x10, #32]
	stp	q0, q1, [x11]
	add	x8, x8, #64
	cmp	x8, #1024
	b.ne	LBB1_11
Ltmp363:
Lloh357:
	adrp	x20, ___TVMBackendFreeWorkspace@GOTPAGE
Ltmp364:
Lloh358:
	ldr	x20, [x20, ___TVMBackendFreeWorkspace@GOTPAGEOFF]
	ldr	x8, [x20]
	mov	w0, #1
	mov	x1, x19
	mov	x2, x21
	blr	x8
	cbnz	w0, LBB1_1
Ltmp365:
	ldr	x8, [x20]
	mov	w0, #1
	mov	x1, x19
	ldr	x2, [sp, #8]
	blr	x8
	cmp	w0, #0
	csetm	w0, ne
	b	LBB1_2
Ltmp366:
	.loh AdrpLdrGot	Lloh355, Lloh356
	.loh AdrpLdrGot	Lloh357, Lloh358
Lfunc_end1:
	.cfi_endproc

	.globl	___truncsfhf2
	.weak_definition	___truncsfhf2
	.p2align	2
___truncsfhf2:
Lfunc_begin2:
	.cfi_startproc
	fmov	w8, s0
	and	w9, w8, #0x7fffffff
	mov	w10, #-947912704
	add	w10, w9, w10
	mov	w11, #-1199570944
	add	w11, w9, w11
	cmp	w10, w11
	b.hs	LBB2_2
	mov	w9, #16384
	movk	w9, #65534, lsl #16
	ubfx	w10, w8, #13, #16
	sub	w11, w10, #28, lsl #12
	and	w12, w8, #0x1fff
	ubfx	w13, w8, #13, #1
	add	w13, w13, w11, uxth
	cmp	w12, #1, lsl #12
	csel	w11, w11, w13, ne
	add	w9, w9, w10
	cmp	w12, #1, lsl #12
	csinc	w9, w11, w9, ls
	lsr	w8, w8, #31
	orr	w0, w9, w8, lsl #15
	ret
LBB2_2:
	mov	w10, #1
	movk	w10, #32640, lsl #16
	cmp	w9, w10
	b.lo	LBB2_4
	mov	w9, #32256
	bfxil	w9, w8, #13, #9
	lsr	w8, w8, #31
	orr	w0, w9, w8, lsl #15
	ret
LBB2_4:
	lsr	w10, w9, #23
	cmp	w10, #142
	b.ls	LBB2_6
	mov	w9, #31744
	lsr	w8, w8, #31
	orr	w0, w9, w8, lsl #15
	ret
LBB2_6:
	lsr	w9, w9, #24
	cmp	w9, #45
	b.hs	LBB2_8
	mov	w9, #0
	lsr	w8, w8, #31
	orr	w0, w9, w8, lsl #15
	ret
LBB2_8:
	mov	w9, #113
	sub	w9, w9, w10
	mov	w11, #8388608
	bfxil	w11, w8, #0, #23
	sub	w10, w10, #81
	lsl	w10, w11, w10
	cmp	w10, #0
	cset	w10, ne
	lsr	w9, w11, w9
	lsr	w11, w9, #13
	and	w12, w9, #0x1fff
	orr	w10, w12, w10
	ubfx	w9, w9, #13, #1
	add	w9, w9, w11
	cmp	w10, #1, lsl #12
	csel	w9, w11, w9, ne
	cmp	w10, #1, lsl #12
	csinc	w9, w9, w11, ls
	lsr	w8, w8, #31
	orr	w0, w9, w8, lsl #15
	ret
Lfunc_end2:
	.cfi_endproc

	.globl	___extendhfsf2
	.weak_definition	___extendhfsf2
	.p2align	2
___extendhfsf2:
Lfunc_begin3:
	.cfi_startproc
	and	w8, w0, #0xffff
	and	w9, w0, #0x7fff
	sub	w10, w9, #1024
	lsr	w10, w10, #11
	cmp	w10, #14
	b.hi	LBB3_3
	mov	w10, #939524096
	add	w9, w10, w9, lsl #13
LBB3_2:
	and	w8, w8, #0x8000
	orr	w8, w9, w8, lsl #16
	fmov	s0, w8
	ret
LBB3_3:
	lsr	w10, w9, #10
	cmp	w10, #31
	b.lo	LBB3_5
	lsl	w9, w9, #13
	orr	w9, w9, #0x7f800000
	and	w8, w8, #0x8000
	orr	w8, w9, w8, lsl #16
	fmov	s0, w8
	ret
LBB3_5:
	cbz	w9, LBB3_2
	lsr	w10, w9, #8
	cmp	w9, #256
	csel	w10, w9, w10, lo
	mov	w11, #24
	mov	w12, #32
	csel	w11, w12, w11, lo
	lsr	w12, w10, #4
	sub	w13, w11, #4
	cmp	w10, #16
	csel	w10, w10, w12, lo
	csel	w11, w11, w13, lo
	lsr	w12, w10, #2
	sub	w13, w11, #2
	cmp	w10, #4
	csel	w10, w10, w12, lo
	csel	w11, w11, w13, lo
	cmp	w10, #2
	mov	w12, #-2
	csneg	w10, w12, w10, hs
	add	w10, w10, w11
	sub	w11, w10, #8
	lsl	w9, w9, w11
	eor	w9, w9, #0x800000
	mov	w11, #1124073472
	sub	w10, w11, w10, lsl #23
	orr	w9, w9, w10
	and	w8, w8, #0x8000
	orr	w8, w9, w8, lsl #16
	fmov	s0, w8
	ret
Lfunc_end3:
	.cfi_endproc

	.section	__DATA,__data
	.globl	___TVMAPISetLastError
	.weak_definition	___TVMAPISetLastError
	.p2align	3, 0x0
___TVMAPISetLastError:
	.quad	0

	.section	__TEXT,__const
l_.str:
	.asciz	"Assert fail: num_args == 6, qgemm_lut_t1_int8_m1024_k8192_n1_b2: num_args should be 6"

l_.str.1:
	.asciz	"Assert fail: not T.isnullptr(args), qgemm_lut_t1_int8_m1024_k8192_n1_b2: TVMValue* arg pointer was NULL"

l_.str.2:
	.asciz	"Assert fail: not T.isnullptr(arg_type_ids), qgemm_lut_t1_int8_m1024_k8192_n1_b2: int* type_codes was NULL"

l_.str.3:
	.asciz	"Assert fail: A_code == 3 or A_code == 13 or A_code == 7 or A_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[0] to be pointer"

l_.str.4:
	.asciz	"Assert fail: LUT_code == 3 or LUT_code == 13 or LUT_code == 7 or LUT_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[1] to be pointer"

l_.str.5:
	.asciz	"Assert fail: Scales_code == 3 or Scales_code == 13 or Scales_code == 7 or Scales_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[2] to be pointer"

l_.str.6:
	.asciz	"Assert fail: LUT_Scales_code == 3 or LUT_Scales_code == 13 or LUT_Scales_code == 7 or LUT_Scales_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[3] to be pointer"

l_.str.7:
	.asciz	"Assert fail: LUT_Biases_code == 3 or LUT_Biases_code == 13 or LUT_Biases_code == 7 or LUT_Biases_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[4] to be pointer"

l_.str.8:
	.asciz	"Assert fail: C_code == 3 or C_code == 13 or C_code == 7 or C_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[5] to be pointer"

l_.str.9:
	.asciz	"Assert fail: not T.isnullptr(A), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A is expected to have non-NULL DLTensor* pointer"

l_.str.10:
	.asciz	"Assert fail: 3 == T.tvm_struct_get(A, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.ndim is expected to equal 3"

l_.str.11:
	.asciz	"Assert fail: not T.isnullptr(LUT), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT is expected to have non-NULL DLTensor* pointer"

l_.str.12:
	.asciz	"Assert fail: 3 == T.tvm_struct_get(LUT, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.ndim is expected to equal 3"

l_.str.13:
	.asciz	"Assert fail: not T.isnullptr(Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales is expected to have non-NULL DLTensor* pointer"

l_.str.14:
	.asciz	"Assert fail: 3 == T.tvm_struct_get(Scales, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.ndim is expected to equal 3"

l_.str.15:
	.asciz	"Assert fail: not T.isnullptr(LUT_Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales is expected to have non-NULL DLTensor* pointer"

l_.str.16:
	.asciz	"Assert fail: 2 == T.tvm_struct_get(LUT_Scales, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.ndim is expected to equal 2"

l_.str.17:
	.asciz	"Assert fail: not T.isnullptr(LUT_Biases), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases is expected to have non-NULL DLTensor* pointer"

l_.str.18:
	.asciz	"Assert fail: 2 == T.tvm_struct_get(LUT_Biases, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.ndim is expected to equal 2"

l_.str.19:
	.asciz	"Assert fail: not T.isnullptr(C), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C is expected to have non-NULL DLTensor* pointer"

l_.str.20:
	.asciz	"Assert fail: 2 == T.tvm_struct_get(C, 0, 4, \"int32\"), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.ndim is expected to equal 2"

l_.str.21:
	.asciz	"Assert fail: T.tvm_struct_get(A, 0, 5, \"uint8\") == T.uint8(1) and T.tvm_struct_get(A, 0, 6, \"uint8\") == T.uint8(8) and T.tvm_struct_get(A, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.dtype is expected to be uint8"

l_.str.22:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[0])"

l_.str.23:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[1]) == 2048, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[1] has an unsatisfied constraint: 2048 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[1])"

l_.str.24:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[2]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[2] has an unsatisfied constraint: 512 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[2])"

l_.str.25:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_strides[2]) and 512 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides: expected to be compact array"

l_.str.26:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(A, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(A, 0, 8, \"uint64\")"

l_.str.27:
	.asciz	"Assert fail: T.tvm_struct_get(A, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(A, 0, 10, \"int32\")"

l_.str.28:
	.asciz	"Assert fail: not T.isnullptr(A), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A is expected to have non-NULL data pointer"

l_.str.29:
	.asciz	"Assert fail: T.tvm_struct_get(LUT, 0, 5, \"uint8\") == T.uint8(0) and T.tvm_struct_get(LUT, 0, 6, \"uint8\") == T.uint8(8) and T.tvm_struct_get(LUT, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.dtype is expected to be int8"

l_.str.30:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[0])"

l_.str.31:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[1]) == 2048, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[1] has an unsatisfied constraint: 2048 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[1])"

l_.str.32:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[2]) == 16, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[2] has an unsatisfied constraint: 16 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[2])"

l_.str.33:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_strides[2]) and 16 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides: expected to be compact array"

l_.str.34:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT, 0, 8, \"uint64\")"

l_.str.35:
	.asciz	"Assert fail: T.tvm_struct_get(LUT, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT, 0, 10, \"int32\")"

l_.str.36:
	.asciz	"Assert fail: dev_id == T.tvm_struct_get(LUT, 0, 9, \"int32\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT, 0, 9, \"int32\")"

l_.str.37:
	.asciz	"Assert fail: not T.isnullptr(LUT), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT is expected to have non-NULL data pointer"

l_.str.38:
	.asciz	"Assert fail: T.tvm_struct_get(Scales, 0, 5, \"uint8\") == T.uint8(2) and T.tvm_struct_get(Scales, 0, 6, \"uint8\") == T.uint8(16) and T.tvm_struct_get(Scales, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.dtype is expected to be float16"

l_.str.39:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[0])"

l_.str.40:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[1]) == 32, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[1] has an unsatisfied constraint: 32 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[1])"

l_.str.41:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[2]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[2] has an unsatisfied constraint: 512 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[2])"

l_.str.42:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_strides[2]) and 512 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides: expected to be compact array"

l_.str.43:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(Scales, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(Scales, 0, 8, \"uint64\")"

l_.str.44:
	.asciz	"Assert fail: T.tvm_struct_get(Scales, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(Scales, 0, 10, \"int32\")"

l_.str.45:
	.asciz	"Assert fail: dev_id == T.tvm_struct_get(Scales, 0, 9, \"int32\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(Scales, 0, 9, \"int32\")"

l_.str.46:
	.asciz	"Assert fail: not T.isnullptr(Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales is expected to have non-NULL data pointer"

l_.str.47:
	.asciz	"Assert fail: T.tvm_struct_get(LUT_Scales, 0, 5, \"uint8\") == T.uint8(2) and T.tvm_struct_get(LUT_Scales, 0, 6, \"uint8\") == T.uint8(16) and T.tvm_struct_get(LUT_Scales, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.dtype is expected to be float16"

l_.str.48:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[0])"

l_.str.49:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[1]) == 128, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape[1] has an unsatisfied constraint: 128 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[1])"

l_.str.50:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides: expected to be compact array"

l_.str.51:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT_Scales, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT_Scales, 0, 8, \"uint64\")"

l_.str.52:
	.asciz	"Assert fail: T.tvm_struct_get(LUT_Scales, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT_Scales, 0, 10, \"int32\")"

l_.str.53:
	.asciz	"Assert fail: dev_id == T.tvm_struct_get(LUT_Scales, 0, 9, \"int32\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT_Scales, 0, 9, \"int32\")"

l_.str.54:
	.asciz	"Assert fail: not T.isnullptr(LUT_Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales is expected to have non-NULL data pointer"

l_.str.55:
	.asciz	"Assert fail: T.tvm_struct_get(LUT_Biases, 0, 5, \"uint8\") == T.uint8(2) and T.tvm_struct_get(LUT_Biases, 0, 6, \"uint8\") == T.uint8(16) and T.tvm_struct_get(LUT_Biases, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.dtype is expected to be float16"

l_.str.56:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[0])"

l_.str.57:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[1]) == 128, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape[1] has an unsatisfied constraint: 128 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[1])"

l_.str.58:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides: expected to be compact array"

l_.str.59:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT_Biases, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT_Biases, 0, 8, \"uint64\")"

l_.str.60:
	.asciz	"Assert fail: T.tvm_struct_get(LUT_Biases, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT_Biases, 0, 10, \"int32\")"

l_.str.61:
	.asciz	"Assert fail: dev_id == T.tvm_struct_get(LUT_Biases, 0, 9, \"int32\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT_Biases, 0, 9, \"int32\")"

l_.str.62:
	.asciz	"Assert fail: not T.isnullptr(LUT_Biases), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases is expected to have non-NULL data pointer"

l_.str.63:
	.asciz	"Assert fail: T.tvm_struct_get(C, 0, 5, \"uint8\") == T.uint8(2) and T.tvm_struct_get(C, 0, 6, \"uint8\") == T.uint8(16) and T.tvm_struct_get(C, 0, 7, \"uint16\") == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.dtype is expected to be float16"

l_.str.64:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape[0] has an unsatisfied constraint: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[0])"

l_.str.65:
	.asciz	"Assert fail: T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[1]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape[1] has an unsatisfied constraint: 512 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[1])"

l_.str.66:
	.asciz	"Assert fail: 1 == T.Cast(\"int32\", qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides: expected to be compact array"

l_.str.67:
	.asciz	"Assert fail: T.uint64(0) == T.tvm_struct_get(C, 0, 8, \"uint64\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(C, 0, 8, \"uint64\")"

l_.str.68:
	.asciz	"Assert fail: T.tvm_struct_get(C, 0, 10, \"int32\") == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(C, 0, 10, \"int32\")"

l_.str.69:
	.asciz	"Assert fail: dev_id == T.tvm_struct_get(C, 0, 9, \"int32\"), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(C, 0, 9, \"int32\")"

l_.str.70:
	.asciz	"Assert fail: not T.isnullptr(C), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C is expected to have non-NULL data pointer"

	.section	__DATA,__data
	.globl	___TVMBackendAllocWorkspace
	.weak_definition	___TVMBackendAllocWorkspace
	.p2align	3, 0x0
___TVMBackendAllocWorkspace:
	.quad	0

	.globl	___TVMBackendFreeWorkspace
	.weak_definition	___TVMBackendFreeWorkspace
	.p2align	3, 0x0
___TVMBackendFreeWorkspace:
	.quad	0

	.section	__TEXT,__const
	.globl	___tvm_main__
	.weak_definition	___tvm_main__
___tvm_main__:
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2"

	.section	__DWARF,__debug_loc,regular,debug
Lsection_debug_loc:
Ldebug_loc0:
.set Lset0, Lfunc_begin0-Lfunc_begin0
	.quad	Lset0
.set Lset1, Ltmp54-Lfunc_begin0
	.quad	Lset1
	.short	1
	.byte	80
.set Lset2, Ltmp54-Lfunc_begin0
	.quad	Lset2
.set Lset3, Ltmp141-Lfunc_begin0
	.quad	Lset3
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset4, Ltmp141-Lfunc_begin0
	.quad	Lset4
.set Lset5, Ltmp142-Lfunc_begin0
	.quad	Lset5
	.short	1
	.byte	80
.set Lset6, Ltmp142-Lfunc_begin0
	.quad	Lset6
.set Lset7, Ltmp143-Lfunc_begin0
	.quad	Lset7
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset8, Ltmp143-Lfunc_begin0
	.quad	Lset8
.set Lset9, Ltmp144-Lfunc_begin0
	.quad	Lset9
	.short	1
	.byte	80
.set Lset10, Ltmp144-Lfunc_begin0
	.quad	Lset10
.set Lset11, Ltmp145-Lfunc_begin0
	.quad	Lset11
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset12, Ltmp145-Lfunc_begin0
	.quad	Lset12
.set Lset13, Ltmp146-Lfunc_begin0
	.quad	Lset13
	.short	1
	.byte	80
.set Lset14, Ltmp146-Lfunc_begin0
	.quad	Lset14
.set Lset15, Ltmp147-Lfunc_begin0
	.quad	Lset15
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset16, Ltmp147-Lfunc_begin0
	.quad	Lset16
.set Lset17, Ltmp148-Lfunc_begin0
	.quad	Lset17
	.short	1
	.byte	80
.set Lset18, Ltmp148-Lfunc_begin0
	.quad	Lset18
.set Lset19, Ltmp149-Lfunc_begin0
	.quad	Lset19
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset20, Ltmp149-Lfunc_begin0
	.quad	Lset20
.set Lset21, Ltmp150-Lfunc_begin0
	.quad	Lset21
	.short	1
	.byte	80
.set Lset22, Ltmp150-Lfunc_begin0
	.quad	Lset22
.set Lset23, Ltmp151-Lfunc_begin0
	.quad	Lset23
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset24, Ltmp151-Lfunc_begin0
	.quad	Lset24
.set Lset25, Ltmp152-Lfunc_begin0
	.quad	Lset25
	.short	1
	.byte	80
.set Lset26, Ltmp152-Lfunc_begin0
	.quad	Lset26
.set Lset27, Ltmp154-Lfunc_begin0
	.quad	Lset27
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset28, Ltmp154-Lfunc_begin0
	.quad	Lset28
.set Lset29, Ltmp155-Lfunc_begin0
	.quad	Lset29
	.short	1
	.byte	80
.set Lset30, Ltmp155-Lfunc_begin0
	.quad	Lset30
.set Lset31, Ltmp156-Lfunc_begin0
	.quad	Lset31
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset32, Ltmp156-Lfunc_begin0
	.quad	Lset32
.set Lset33, Ltmp157-Lfunc_begin0
	.quad	Lset33
	.short	1
	.byte	80
.set Lset34, Ltmp157-Lfunc_begin0
	.quad	Lset34
.set Lset35, Ltmp158-Lfunc_begin0
	.quad	Lset35
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset36, Ltmp158-Lfunc_begin0
	.quad	Lset36
.set Lset37, Ltmp159-Lfunc_begin0
	.quad	Lset37
	.short	1
	.byte	80
.set Lset38, Ltmp159-Lfunc_begin0
	.quad	Lset38
.set Lset39, Ltmp160-Lfunc_begin0
	.quad	Lset39
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset40, Ltmp160-Lfunc_begin0
	.quad	Lset40
.set Lset41, Ltmp161-Lfunc_begin0
	.quad	Lset41
	.short	1
	.byte	80
.set Lset42, Ltmp161-Lfunc_begin0
	.quad	Lset42
.set Lset43, Ltmp162-Lfunc_begin0
	.quad	Lset43
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset44, Ltmp162-Lfunc_begin0
	.quad	Lset44
.set Lset45, Ltmp163-Lfunc_begin0
	.quad	Lset45
	.short	1
	.byte	80
.set Lset46, Ltmp163-Lfunc_begin0
	.quad	Lset46
.set Lset47, Ltmp164-Lfunc_begin0
	.quad	Lset47
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset48, Ltmp164-Lfunc_begin0
	.quad	Lset48
.set Lset49, Ltmp165-Lfunc_begin0
	.quad	Lset49
	.short	1
	.byte	80
.set Lset50, Ltmp165-Lfunc_begin0
	.quad	Lset50
.set Lset51, Ltmp166-Lfunc_begin0
	.quad	Lset51
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset52, Ltmp166-Lfunc_begin0
	.quad	Lset52
.set Lset53, Ltmp167-Lfunc_begin0
	.quad	Lset53
	.short	1
	.byte	80
.set Lset54, Ltmp167-Lfunc_begin0
	.quad	Lset54
.set Lset55, Ltmp168-Lfunc_begin0
	.quad	Lset55
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset56, Ltmp168-Lfunc_begin0
	.quad	Lset56
.set Lset57, Ltmp169-Lfunc_begin0
	.quad	Lset57
	.short	1
	.byte	80
.set Lset58, Ltmp169-Lfunc_begin0
	.quad	Lset58
.set Lset59, Ltmp170-Lfunc_begin0
	.quad	Lset59
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset60, Ltmp170-Lfunc_begin0
	.quad	Lset60
.set Lset61, Ltmp171-Lfunc_begin0
	.quad	Lset61
	.short	1
	.byte	80
.set Lset62, Ltmp171-Lfunc_begin0
	.quad	Lset62
.set Lset63, Ltmp172-Lfunc_begin0
	.quad	Lset63
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset64, Ltmp172-Lfunc_begin0
	.quad	Lset64
.set Lset65, Ltmp173-Lfunc_begin0
	.quad	Lset65
	.short	1
	.byte	80
.set Lset66, Ltmp173-Lfunc_begin0
	.quad	Lset66
.set Lset67, Ltmp174-Lfunc_begin0
	.quad	Lset67
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset68, Ltmp174-Lfunc_begin0
	.quad	Lset68
.set Lset69, Ltmp175-Lfunc_begin0
	.quad	Lset69
	.short	1
	.byte	80
.set Lset70, Ltmp175-Lfunc_begin0
	.quad	Lset70
.set Lset71, Ltmp176-Lfunc_begin0
	.quad	Lset71
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset72, Ltmp176-Lfunc_begin0
	.quad	Lset72
.set Lset73, Ltmp177-Lfunc_begin0
	.quad	Lset73
	.short	1
	.byte	80
.set Lset74, Ltmp177-Lfunc_begin0
	.quad	Lset74
.set Lset75, Ltmp178-Lfunc_begin0
	.quad	Lset75
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset76, Ltmp178-Lfunc_begin0
	.quad	Lset76
.set Lset77, Ltmp179-Lfunc_begin0
	.quad	Lset77
	.short	1
	.byte	80
.set Lset78, Ltmp179-Lfunc_begin0
	.quad	Lset78
.set Lset79, Ltmp180-Lfunc_begin0
	.quad	Lset79
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset80, Ltmp180-Lfunc_begin0
	.quad	Lset80
.set Lset81, Ltmp182-Lfunc_begin0
	.quad	Lset81
	.short	1
	.byte	80
.set Lset82, Ltmp182-Lfunc_begin0
	.quad	Lset82
.set Lset83, Ltmp183-Lfunc_begin0
	.quad	Lset83
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset84, Ltmp183-Lfunc_begin0
	.quad	Lset84
.set Lset85, Ltmp185-Lfunc_begin0
	.quad	Lset85
	.short	1
	.byte	80
.set Lset86, Ltmp185-Lfunc_begin0
	.quad	Lset86
.set Lset87, Ltmp186-Lfunc_begin0
	.quad	Lset87
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset88, Ltmp186-Lfunc_begin0
	.quad	Lset88
.set Lset89, Ltmp188-Lfunc_begin0
	.quad	Lset89
	.short	1
	.byte	80
.set Lset90, Ltmp188-Lfunc_begin0
	.quad	Lset90
.set Lset91, Ltmp189-Lfunc_begin0
	.quad	Lset91
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset92, Ltmp189-Lfunc_begin0
	.quad	Lset92
.set Lset93, Ltmp191-Lfunc_begin0
	.quad	Lset93
	.short	1
	.byte	80
.set Lset94, Ltmp191-Lfunc_begin0
	.quad	Lset94
.set Lset95, Ltmp192-Lfunc_begin0
	.quad	Lset95
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset96, Ltmp192-Lfunc_begin0
	.quad	Lset96
.set Lset97, Ltmp194-Lfunc_begin0
	.quad	Lset97
	.short	1
	.byte	80
.set Lset98, Ltmp194-Lfunc_begin0
	.quad	Lset98
.set Lset99, Ltmp195-Lfunc_begin0
	.quad	Lset99
	.short	3
	.byte	163
	.byte	1
	.byte	80
.set Lset100, Ltmp195-Lfunc_begin0
	.quad	Lset100
.set Lset101, Ltmp197-Lfunc_begin0
	.quad	Lset101
	.short	1
	.byte	80
.set Lset102, Ltmp197-Lfunc_begin0
	.quad	Lset102
.set Lset103, Lfunc_end0-Lfunc_begin0
	.quad	Lset103
	.short	3
	.byte	163
	.byte	1
	.byte	80
	.quad	0
	.quad	0
Ldebug_loc1:
.set Lset104, Lfunc_begin0-Lfunc_begin0
	.quad	Lset104
.set Lset105, Ltmp57-Lfunc_begin0
	.quad	Lset105
	.short	1
	.byte	81
.set Lset106, Ltmp57-Lfunc_begin0
	.quad	Lset106
.set Lset107, Ltmp141-Lfunc_begin0
	.quad	Lset107
	.short	3
	.byte	163
	.byte	1
	.byte	81
.set Lset108, Ltmp141-Lfunc_begin0
	.quad	Lset108
.set Lset109, Ltmp153-Lfunc_begin0
	.quad	Lset109
	.short	1
	.byte	81
.set Lset110, Ltmp154-Lfunc_begin0
	.quad	Lset110
.set Lset111, Ltmp198-Lfunc_begin0
	.quad	Lset111
	.short	1
	.byte	81
.set Lset112, Ltmp198-Lfunc_begin0
	.quad	Lset112
.set Lset113, Lfunc_end0-Lfunc_begin0
	.quad	Lset113
	.short	3
	.byte	163
	.byte	1
	.byte	81
	.quad	0
	.quad	0
Ldebug_loc2:
.set Lset114, Lfunc_begin0-Lfunc_begin0
	.quad	Lset114
.set Lset115, Ltmp55-Lfunc_begin0
	.quad	Lset115
	.short	1
	.byte	82
.set Lset116, Ltmp55-Lfunc_begin0
	.quad	Lset116
.set Lset117, Ltmp141-Lfunc_begin0
	.quad	Lset117
	.short	3
	.byte	163
	.byte	1
	.byte	82
.set Lset118, Ltmp141-Lfunc_begin0
	.quad	Lset118
.set Lset119, Ltmp153-Lfunc_begin0
	.quad	Lset119
	.short	1
	.byte	82
.set Lset120, Ltmp154-Lfunc_begin0
	.quad	Lset120
.set Lset121, Ltmp198-Lfunc_begin0
	.quad	Lset121
	.short	1
	.byte	82
.set Lset122, Ltmp198-Lfunc_begin0
	.quad	Lset122
.set Lset123, Lfunc_end0-Lfunc_begin0
	.quad	Lset123
	.short	3
	.byte	163
	.byte	1
	.byte	82
	.quad	0
	.quad	0
Ldebug_loc3:
.set Lset124, Lfunc_begin0-Lfunc_begin0
	.quad	Lset124
.set Lset125, Ltmp59-Lfunc_begin0
	.quad	Lset125
	.short	1
	.byte	83
.set Lset126, Ltmp59-Lfunc_begin0
	.quad	Lset126
.set Lset127, Ltmp141-Lfunc_begin0
	.quad	Lset127
	.short	3
	.byte	163
	.byte	1
	.byte	83
.set Lset128, Ltmp141-Lfunc_begin0
	.quad	Lset128
.set Lset129, Ltmp153-Lfunc_begin0
	.quad	Lset129
	.short	1
	.byte	83
.set Lset130, Ltmp154-Lfunc_begin0
	.quad	Lset130
.set Lset131, Ltmp198-Lfunc_begin0
	.quad	Lset131
	.short	1
	.byte	83
.set Lset132, Ltmp198-Lfunc_begin0
	.quad	Lset132
.set Lset133, Lfunc_end0-Lfunc_begin0
	.quad	Lset133
	.short	3
	.byte	163
	.byte	1
	.byte	83
	.quad	0
	.quad	0
Ldebug_loc4:
.set Lset134, Lfunc_begin0-Lfunc_begin0
	.quad	Lset134
.set Lset135, Ltmp61-Lfunc_begin0
	.quad	Lset135
	.short	1
	.byte	84
.set Lset136, Ltmp61-Lfunc_begin0
	.quad	Lset136
.set Lset137, Ltmp141-Lfunc_begin0
	.quad	Lset137
	.short	3
	.byte	163
	.byte	1
	.byte	84
.set Lset138, Ltmp141-Lfunc_begin0
	.quad	Lset138
.set Lset139, Ltmp153-Lfunc_begin0
	.quad	Lset139
	.short	1
	.byte	84
.set Lset140, Ltmp154-Lfunc_begin0
	.quad	Lset140
.set Lset141, Ltmp198-Lfunc_begin0
	.quad	Lset141
	.short	1
	.byte	84
.set Lset142, Ltmp198-Lfunc_begin0
	.quad	Lset142
.set Lset143, Lfunc_end0-Lfunc_begin0
	.quad	Lset143
	.short	3
	.byte	163
	.byte	1
	.byte	84
	.quad	0
	.quad	0
Ldebug_loc5:
.set Lset144, Lfunc_begin0-Lfunc_begin0
	.quad	Lset144
.set Lset145, Ltmp63-Lfunc_begin0
	.quad	Lset145
	.short	1
	.byte	85
.set Lset146, Ltmp63-Lfunc_begin0
	.quad	Lset146
.set Lset147, Ltmp141-Lfunc_begin0
	.quad	Lset147
	.short	3
	.byte	163
	.byte	1
	.byte	85
.set Lset148, Ltmp141-Lfunc_begin0
	.quad	Lset148
.set Lset149, Ltmp153-Lfunc_begin0
	.quad	Lset149
	.short	1
	.byte	85
.set Lset150, Ltmp154-Lfunc_begin0
	.quad	Lset150
.set Lset151, Ltmp198-Lfunc_begin0
	.quad	Lset151
	.short	1
	.byte	85
.set Lset152, Ltmp198-Lfunc_begin0
	.quad	Lset152
.set Lset153, Lfunc_end0-Lfunc_begin0
	.quad	Lset153
	.short	3
	.byte	163
	.byte	1
	.byte	85
	.quad	0
	.quad	0
Ldebug_loc6:
.set Lset154, Ltmp4-Lfunc_begin0
	.quad	Lset154
.set Lset155, Ltmp5-Lfunc_begin0
	.quad	Lset155
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc7:
.set Lset156, Ltmp7-Lfunc_begin0
	.quad	Lset156
.set Lset157, Ltmp9-Lfunc_begin0
	.quad	Lset157
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc8:
.set Lset158, Ltmp11-Lfunc_begin0
	.quad	Lset158
.set Lset159, Ltmp13-Lfunc_begin0
	.quad	Lset159
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc9:
.set Lset160, Ltmp15-Lfunc_begin0
	.quad	Lset160
.set Lset161, Ltmp17-Lfunc_begin0
	.quad	Lset161
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc10:
.set Lset162, Ltmp19-Lfunc_begin0
	.quad	Lset162
.set Lset163, Ltmp21-Lfunc_begin0
	.quad	Lset163
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc11:
.set Lset164, Ltmp23-Lfunc_begin0
	.quad	Lset164
.set Lset165, Ltmp25-Lfunc_begin0
	.quad	Lset165
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc12:
.set Lset166, Ltmp42-Lfunc_begin0
	.quad	Lset166
.set Lset167, Ltmp135-Lfunc_begin0
	.quad	Lset167
	.short	2
	.byte	120
	.byte	0
.set Lset168, Ltmp180-Lfunc_begin0
	.quad	Lset168
.set Lset169, Ltmp181-Lfunc_begin0
	.quad	Lset169
	.short	2
	.byte	120
	.byte	0
.set Lset170, Ltmp183-Lfunc_begin0
	.quad	Lset170
.set Lset171, Ltmp184-Lfunc_begin0
	.quad	Lset171
	.short	2
	.byte	120
	.byte	0
.set Lset172, Ltmp186-Lfunc_begin0
	.quad	Lset172
.set Lset173, Ltmp187-Lfunc_begin0
	.quad	Lset173
	.short	2
	.byte	120
	.byte	0
.set Lset174, Ltmp189-Lfunc_begin0
	.quad	Lset174
.set Lset175, Ltmp190-Lfunc_begin0
	.quad	Lset175
	.short	2
	.byte	120
	.byte	0
.set Lset176, Ltmp192-Lfunc_begin0
	.quad	Lset176
.set Lset177, Ltmp193-Lfunc_begin0
	.quad	Lset177
	.short	2
	.byte	120
	.byte	0
.set Lset178, Ltmp195-Lfunc_begin0
	.quad	Lset178
.set Lset179, Ltmp196-Lfunc_begin0
	.quad	Lset179
	.short	2
	.byte	120
	.byte	0
.set Lset180, Ltmp198-Lfunc_begin0
	.quad	Lset180
.set Lset181, Ltmp199-Lfunc_begin0
	.quad	Lset181
	.short	2
	.byte	120
	.byte	0
.set Lset182, Ltmp201-Lfunc_begin0
	.quad	Lset182
.set Lset183, Ltmp202-Lfunc_begin0
	.quad	Lset183
	.short	2
	.byte	120
	.byte	0
.set Lset184, Ltmp204-Lfunc_begin0
	.quad	Lset184
.set Lset185, Ltmp205-Lfunc_begin0
	.quad	Lset185
	.short	2
	.byte	120
	.byte	0
.set Lset186, Ltmp207-Lfunc_begin0
	.quad	Lset186
.set Lset187, Ltmp208-Lfunc_begin0
	.quad	Lset187
	.short	2
	.byte	120
	.byte	0
.set Lset188, Ltmp210-Lfunc_begin0
	.quad	Lset188
.set Lset189, Ltmp211-Lfunc_begin0
	.quad	Lset189
	.short	2
	.byte	120
	.byte	0
.set Lset190, Ltmp213-Lfunc_begin0
	.quad	Lset190
.set Lset191, Ltmp214-Lfunc_begin0
	.quad	Lset191
	.short	2
	.byte	120
	.byte	0
.set Lset192, Ltmp216-Lfunc_begin0
	.quad	Lset192
.set Lset193, Ltmp217-Lfunc_begin0
	.quad	Lset193
	.short	2
	.byte	120
	.byte	0
.set Lset194, Ltmp219-Lfunc_begin0
	.quad	Lset194
.set Lset195, Ltmp220-Lfunc_begin0
	.quad	Lset195
	.short	2
	.byte	120
	.byte	0
.set Lset196, Ltmp222-Lfunc_begin0
	.quad	Lset196
.set Lset197, Ltmp223-Lfunc_begin0
	.quad	Lset197
	.short	2
	.byte	120
	.byte	0
.set Lset198, Ltmp225-Lfunc_begin0
	.quad	Lset198
.set Lset199, Ltmp226-Lfunc_begin0
	.quad	Lset199
	.short	2
	.byte	120
	.byte	0
.set Lset200, Ltmp228-Lfunc_begin0
	.quad	Lset200
.set Lset201, Ltmp229-Lfunc_begin0
	.quad	Lset201
	.short	2
	.byte	120
	.byte	0
.set Lset202, Ltmp231-Lfunc_begin0
	.quad	Lset202
.set Lset203, Ltmp232-Lfunc_begin0
	.quad	Lset203
	.short	2
	.byte	120
	.byte	0
.set Lset204, Ltmp234-Lfunc_begin0
	.quad	Lset204
.set Lset205, Ltmp235-Lfunc_begin0
	.quad	Lset205
	.short	2
	.byte	120
	.byte	0
.set Lset206, Ltmp237-Lfunc_begin0
	.quad	Lset206
.set Lset207, Ltmp238-Lfunc_begin0
	.quad	Lset207
	.short	2
	.byte	120
	.byte	0
.set Lset208, Ltmp240-Lfunc_begin0
	.quad	Lset208
.set Lset209, Ltmp241-Lfunc_begin0
	.quad	Lset209
	.short	2
	.byte	120
	.byte	0
.set Lset210, Ltmp243-Lfunc_begin0
	.quad	Lset210
.set Lset211, Ltmp244-Lfunc_begin0
	.quad	Lset211
	.short	2
	.byte	120
	.byte	0
.set Lset212, Ltmp246-Lfunc_begin0
	.quad	Lset212
.set Lset213, Ltmp247-Lfunc_begin0
	.quad	Lset213
	.short	2
	.byte	120
	.byte	0
.set Lset214, Ltmp249-Lfunc_begin0
	.quad	Lset214
.set Lset215, Ltmp250-Lfunc_begin0
	.quad	Lset215
	.short	2
	.byte	120
	.byte	0
.set Lset216, Ltmp252-Lfunc_begin0
	.quad	Lset216
.set Lset217, Ltmp253-Lfunc_begin0
	.quad	Lset217
	.short	2
	.byte	120
	.byte	0
.set Lset218, Ltmp255-Lfunc_begin0
	.quad	Lset218
.set Lset219, Ltmp256-Lfunc_begin0
	.quad	Lset219
	.short	2
	.byte	120
	.byte	0
.set Lset220, Ltmp258-Lfunc_begin0
	.quad	Lset220
.set Lset221, Ltmp259-Lfunc_begin0
	.quad	Lset221
	.short	2
	.byte	120
	.byte	0
.set Lset222, Ltmp261-Lfunc_begin0
	.quad	Lset222
.set Lset223, Ltmp262-Lfunc_begin0
	.quad	Lset223
	.short	2
	.byte	120
	.byte	0
.set Lset224, Ltmp264-Lfunc_begin0
	.quad	Lset224
.set Lset225, Ltmp265-Lfunc_begin0
	.quad	Lset225
	.short	2
	.byte	120
	.byte	0
.set Lset226, Ltmp267-Lfunc_begin0
	.quad	Lset226
.set Lset227, Ltmp268-Lfunc_begin0
	.quad	Lset227
	.short	2
	.byte	120
	.byte	0
.set Lset228, Ltmp270-Lfunc_begin0
	.quad	Lset228
.set Lset229, Ltmp271-Lfunc_begin0
	.quad	Lset229
	.short	2
	.byte	120
	.byte	0
.set Lset230, Ltmp273-Lfunc_begin0
	.quad	Lset230
.set Lset231, Ltmp274-Lfunc_begin0
	.quad	Lset231
	.short	2
	.byte	120
	.byte	0
.set Lset232, Ltmp276-Lfunc_begin0
	.quad	Lset232
.set Lset233, Ltmp277-Lfunc_begin0
	.quad	Lset233
	.short	2
	.byte	120
	.byte	0
.set Lset234, Ltmp279-Lfunc_begin0
	.quad	Lset234
.set Lset235, Ltmp280-Lfunc_begin0
	.quad	Lset235
	.short	2
	.byte	120
	.byte	0
.set Lset236, Ltmp282-Lfunc_begin0
	.quad	Lset236
.set Lset237, Ltmp283-Lfunc_begin0
	.quad	Lset237
	.short	2
	.byte	120
	.byte	0
.set Lset238, Ltmp285-Lfunc_begin0
	.quad	Lset238
.set Lset239, Ltmp286-Lfunc_begin0
	.quad	Lset239
	.short	2
	.byte	120
	.byte	0
.set Lset240, Ltmp288-Lfunc_begin0
	.quad	Lset240
.set Lset241, Ltmp289-Lfunc_begin0
	.quad	Lset241
	.short	2
	.byte	120
	.byte	0
.set Lset242, Ltmp291-Lfunc_begin0
	.quad	Lset242
.set Lset243, Ltmp292-Lfunc_begin0
	.quad	Lset243
	.short	2
	.byte	120
	.byte	0
.set Lset244, Ltmp294-Lfunc_begin0
	.quad	Lset244
.set Lset245, Ltmp295-Lfunc_begin0
	.quad	Lset245
	.short	2
	.byte	120
	.byte	0
.set Lset246, Ltmp297-Lfunc_begin0
	.quad	Lset246
.set Lset247, Ltmp298-Lfunc_begin0
	.quad	Lset247
	.short	2
	.byte	120
	.byte	0
.set Lset248, Ltmp300-Lfunc_begin0
	.quad	Lset248
.set Lset249, Ltmp301-Lfunc_begin0
	.quad	Lset249
	.short	2
	.byte	120
	.byte	0
.set Lset250, Ltmp303-Lfunc_begin0
	.quad	Lset250
.set Lset251, Ltmp304-Lfunc_begin0
	.quad	Lset251
	.short	2
	.byte	120
	.byte	0
.set Lset252, Ltmp306-Lfunc_begin0
	.quad	Lset252
.set Lset253, Ltmp307-Lfunc_begin0
	.quad	Lset253
	.short	2
	.byte	120
	.byte	0
.set Lset254, Ltmp309-Lfunc_begin0
	.quad	Lset254
.set Lset255, Ltmp310-Lfunc_begin0
	.quad	Lset255
	.short	2
	.byte	120
	.byte	0
.set Lset256, Ltmp312-Lfunc_begin0
	.quad	Lset256
.set Lset257, Ltmp313-Lfunc_begin0
	.quad	Lset257
	.short	2
	.byte	120
	.byte	0
.set Lset258, Ltmp315-Lfunc_begin0
	.quad	Lset258
.set Lset259, Ltmp316-Lfunc_begin0
	.quad	Lset259
	.short	2
	.byte	120
	.byte	0
.set Lset260, Ltmp318-Lfunc_begin0
	.quad	Lset260
.set Lset261, Ltmp319-Lfunc_begin0
	.quad	Lset261
	.short	2
	.byte	120
	.byte	0
.set Lset262, Ltmp321-Lfunc_begin0
	.quad	Lset262
.set Lset263, Ltmp322-Lfunc_begin0
	.quad	Lset263
	.short	2
	.byte	120
	.byte	0
.set Lset264, Ltmp324-Lfunc_begin0
	.quad	Lset264
.set Lset265, Ltmp325-Lfunc_begin0
	.quad	Lset265
	.short	2
	.byte	120
	.byte	0
.set Lset266, Ltmp327-Lfunc_begin0
	.quad	Lset266
.set Lset267, Ltmp328-Lfunc_begin0
	.quad	Lset267
	.short	2
	.byte	120
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc13:
.set Lset268, Ltmp39-Lfunc_begin0
	.quad	Lset268
.set Lset269, Ltmp123-Lfunc_begin0
	.quad	Lset269
	.short	2
	.byte	121
	.byte	0
.set Lset270, Ltmp176-Lfunc_begin0
	.quad	Lset270
.set Lset271, Ltmp306-Lfunc_begin0
	.quad	Lset271
	.short	2
	.byte	121
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc14:
.set Lset272, Ltmp36-Lfunc_begin0
	.quad	Lset272
.set Lset273, Ltmp111-Lfunc_begin0
	.quad	Lset273
	.short	2
	.byte	124
	.byte	0
.set Lset274, Ltmp172-Lfunc_begin0
	.quad	Lset274
.set Lset275, Ltmp282-Lfunc_begin0
	.quad	Lset275
	.short	2
	.byte	124
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc15:
.set Lset276, Ltmp33-Lfunc_begin0
	.quad	Lset276
.set Lset277, Ltmp99-Lfunc_begin0
	.quad	Lset277
	.short	2
	.byte	126
	.byte	0
.set Lset278, Ltmp168-Lfunc_begin0
	.quad	Lset278
.set Lset279, Ltmp258-Lfunc_begin0
	.quad	Lset279
	.short	2
	.byte	126
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc16:
.set Lset280, Ltmp30-Lfunc_begin0
	.quad	Lset280
.set Lset281, Ltmp85-Lfunc_begin0
	.quad	Lset281
	.short	2
	.byte	129
	.byte	0
.set Lset282, Ltmp164-Lfunc_begin0
	.quad	Lset282
.set Lset283, Ltmp231-Lfunc_begin0
	.quad	Lset283
	.short	2
	.byte	129
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc17:
.set Lset284, Ltmp27-Lfunc_begin0
	.quad	Lset284
.set Lset285, Ltmp71-Lfunc_begin0
	.quad	Lset285
	.short	2
	.byte	132
	.byte	0
.set Lset286, Ltmp160-Lfunc_begin0
	.quad	Lset286
.set Lset287, Ltmp204-Lfunc_begin0
	.quad	Lset287
	.short	2
	.byte	132
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc18:
.set Lset288, Ltmp55-Lfunc_begin0
	.quad	Lset288
.set Lset289, Ltmp141-Lfunc_begin0
	.quad	Lset289
	.short	2
	.byte	114
	.byte	0
.set Lset290, Ltmp198-Lfunc_begin0
	.quad	Lset290
.set Lset291, Lfunc_end0-Lfunc_begin0
	.quad	Lset291
	.short	2
	.byte	114
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc19:
.set Lset292, Ltmp54-Lfunc_begin0
	.quad	Lset292
.set Lset293, Ltmp141-Lfunc_begin0
	.quad	Lset293
	.short	2
	.byte	112
	.byte	0
.set Lset294, Ltmp198-Lfunc_begin0
	.quad	Lset294
.set Lset295, Ltmp200-Lfunc_begin0
	.quad	Lset295
	.short	2
	.byte	112
	.byte	0
.set Lset296, Ltmp201-Lfunc_begin0
	.quad	Lset296
.set Lset297, Ltmp203-Lfunc_begin0
	.quad	Lset297
	.short	2
	.byte	112
	.byte	0
.set Lset298, Ltmp204-Lfunc_begin0
	.quad	Lset298
.set Lset299, Ltmp206-Lfunc_begin0
	.quad	Lset299
	.short	2
	.byte	112
	.byte	0
.set Lset300, Ltmp207-Lfunc_begin0
	.quad	Lset300
.set Lset301, Ltmp209-Lfunc_begin0
	.quad	Lset301
	.short	2
	.byte	112
	.byte	0
.set Lset302, Ltmp210-Lfunc_begin0
	.quad	Lset302
.set Lset303, Ltmp212-Lfunc_begin0
	.quad	Lset303
	.short	2
	.byte	112
	.byte	0
.set Lset304, Ltmp213-Lfunc_begin0
	.quad	Lset304
.set Lset305, Ltmp215-Lfunc_begin0
	.quad	Lset305
	.short	2
	.byte	112
	.byte	0
.set Lset306, Ltmp216-Lfunc_begin0
	.quad	Lset306
.set Lset307, Ltmp218-Lfunc_begin0
	.quad	Lset307
	.short	2
	.byte	112
	.byte	0
.set Lset308, Ltmp219-Lfunc_begin0
	.quad	Lset308
.set Lset309, Ltmp221-Lfunc_begin0
	.quad	Lset309
	.short	2
	.byte	112
	.byte	0
.set Lset310, Ltmp222-Lfunc_begin0
	.quad	Lset310
.set Lset311, Ltmp224-Lfunc_begin0
	.quad	Lset311
	.short	2
	.byte	112
	.byte	0
.set Lset312, Ltmp225-Lfunc_begin0
	.quad	Lset312
.set Lset313, Ltmp227-Lfunc_begin0
	.quad	Lset313
	.short	2
	.byte	112
	.byte	0
.set Lset314, Ltmp228-Lfunc_begin0
	.quad	Lset314
.set Lset315, Ltmp230-Lfunc_begin0
	.quad	Lset315
	.short	2
	.byte	112
	.byte	0
.set Lset316, Ltmp231-Lfunc_begin0
	.quad	Lset316
.set Lset317, Ltmp233-Lfunc_begin0
	.quad	Lset317
	.short	2
	.byte	112
	.byte	0
.set Lset318, Ltmp234-Lfunc_begin0
	.quad	Lset318
.set Lset319, Ltmp236-Lfunc_begin0
	.quad	Lset319
	.short	2
	.byte	112
	.byte	0
.set Lset320, Ltmp237-Lfunc_begin0
	.quad	Lset320
.set Lset321, Ltmp239-Lfunc_begin0
	.quad	Lset321
	.short	2
	.byte	112
	.byte	0
.set Lset322, Ltmp240-Lfunc_begin0
	.quad	Lset322
.set Lset323, Ltmp242-Lfunc_begin0
	.quad	Lset323
	.short	2
	.byte	112
	.byte	0
.set Lset324, Ltmp243-Lfunc_begin0
	.quad	Lset324
.set Lset325, Ltmp245-Lfunc_begin0
	.quad	Lset325
	.short	2
	.byte	112
	.byte	0
.set Lset326, Ltmp246-Lfunc_begin0
	.quad	Lset326
.set Lset327, Ltmp248-Lfunc_begin0
	.quad	Lset327
	.short	2
	.byte	112
	.byte	0
.set Lset328, Ltmp249-Lfunc_begin0
	.quad	Lset328
.set Lset329, Ltmp251-Lfunc_begin0
	.quad	Lset329
	.short	2
	.byte	112
	.byte	0
.set Lset330, Ltmp252-Lfunc_begin0
	.quad	Lset330
.set Lset331, Ltmp254-Lfunc_begin0
	.quad	Lset331
	.short	2
	.byte	112
	.byte	0
.set Lset332, Ltmp255-Lfunc_begin0
	.quad	Lset332
.set Lset333, Ltmp257-Lfunc_begin0
	.quad	Lset333
	.short	2
	.byte	112
	.byte	0
.set Lset334, Ltmp258-Lfunc_begin0
	.quad	Lset334
.set Lset335, Ltmp260-Lfunc_begin0
	.quad	Lset335
	.short	2
	.byte	112
	.byte	0
.set Lset336, Ltmp261-Lfunc_begin0
	.quad	Lset336
.set Lset337, Ltmp263-Lfunc_begin0
	.quad	Lset337
	.short	2
	.byte	112
	.byte	0
.set Lset338, Ltmp264-Lfunc_begin0
	.quad	Lset338
.set Lset339, Ltmp266-Lfunc_begin0
	.quad	Lset339
	.short	2
	.byte	112
	.byte	0
.set Lset340, Ltmp267-Lfunc_begin0
	.quad	Lset340
.set Lset341, Ltmp269-Lfunc_begin0
	.quad	Lset341
	.short	2
	.byte	112
	.byte	0
.set Lset342, Ltmp270-Lfunc_begin0
	.quad	Lset342
.set Lset343, Ltmp272-Lfunc_begin0
	.quad	Lset343
	.short	2
	.byte	112
	.byte	0
.set Lset344, Ltmp273-Lfunc_begin0
	.quad	Lset344
.set Lset345, Ltmp275-Lfunc_begin0
	.quad	Lset345
	.short	2
	.byte	112
	.byte	0
.set Lset346, Ltmp276-Lfunc_begin0
	.quad	Lset346
.set Lset347, Ltmp278-Lfunc_begin0
	.quad	Lset347
	.short	2
	.byte	112
	.byte	0
.set Lset348, Ltmp279-Lfunc_begin0
	.quad	Lset348
.set Lset349, Ltmp281-Lfunc_begin0
	.quad	Lset349
	.short	2
	.byte	112
	.byte	0
.set Lset350, Ltmp282-Lfunc_begin0
	.quad	Lset350
.set Lset351, Ltmp284-Lfunc_begin0
	.quad	Lset351
	.short	2
	.byte	112
	.byte	0
.set Lset352, Ltmp285-Lfunc_begin0
	.quad	Lset352
.set Lset353, Ltmp287-Lfunc_begin0
	.quad	Lset353
	.short	2
	.byte	112
	.byte	0
.set Lset354, Ltmp288-Lfunc_begin0
	.quad	Lset354
.set Lset355, Ltmp290-Lfunc_begin0
	.quad	Lset355
	.short	2
	.byte	112
	.byte	0
.set Lset356, Ltmp291-Lfunc_begin0
	.quad	Lset356
.set Lset357, Ltmp293-Lfunc_begin0
	.quad	Lset357
	.short	2
	.byte	112
	.byte	0
.set Lset358, Ltmp294-Lfunc_begin0
	.quad	Lset358
.set Lset359, Ltmp296-Lfunc_begin0
	.quad	Lset359
	.short	2
	.byte	112
	.byte	0
.set Lset360, Ltmp297-Lfunc_begin0
	.quad	Lset360
.set Lset361, Ltmp299-Lfunc_begin0
	.quad	Lset361
	.short	2
	.byte	112
	.byte	0
.set Lset362, Ltmp300-Lfunc_begin0
	.quad	Lset362
.set Lset363, Ltmp302-Lfunc_begin0
	.quad	Lset363
	.short	2
	.byte	112
	.byte	0
.set Lset364, Ltmp303-Lfunc_begin0
	.quad	Lset364
.set Lset365, Ltmp305-Lfunc_begin0
	.quad	Lset365
	.short	2
	.byte	112
	.byte	0
.set Lset366, Ltmp306-Lfunc_begin0
	.quad	Lset366
.set Lset367, Ltmp308-Lfunc_begin0
	.quad	Lset367
	.short	2
	.byte	112
	.byte	0
.set Lset368, Ltmp309-Lfunc_begin0
	.quad	Lset368
.set Lset369, Ltmp311-Lfunc_begin0
	.quad	Lset369
	.short	2
	.byte	112
	.byte	0
.set Lset370, Ltmp312-Lfunc_begin0
	.quad	Lset370
.set Lset371, Ltmp314-Lfunc_begin0
	.quad	Lset371
	.short	2
	.byte	112
	.byte	0
.set Lset372, Ltmp315-Lfunc_begin0
	.quad	Lset372
.set Lset373, Ltmp317-Lfunc_begin0
	.quad	Lset373
	.short	2
	.byte	112
	.byte	0
.set Lset374, Ltmp318-Lfunc_begin0
	.quad	Lset374
.set Lset375, Ltmp320-Lfunc_begin0
	.quad	Lset375
	.short	2
	.byte	112
	.byte	0
.set Lset376, Ltmp321-Lfunc_begin0
	.quad	Lset376
.set Lset377, Ltmp323-Lfunc_begin0
	.quad	Lset377
	.short	2
	.byte	112
	.byte	0
.set Lset378, Ltmp324-Lfunc_begin0
	.quad	Lset378
.set Lset379, Ltmp326-Lfunc_begin0
	.quad	Lset379
	.short	2
	.byte	112
	.byte	0
.set Lset380, Ltmp327-Lfunc_begin0
	.quad	Lset380
.set Lset381, Ltmp329-Lfunc_begin0
	.quad	Lset381
	.short	2
	.byte	112
	.byte	0
.set Lset382, Ltmp330-Lfunc_begin0
	.quad	Lset382
.set Lset383, Ltmp331-Lfunc_begin0
	.quad	Lset383
	.short	2
	.byte	112
	.byte	0
.set Lset384, Ltmp332-Lfunc_begin0
	.quad	Lset384
.set Lset385, Ltmp333-Lfunc_begin0
	.quad	Lset385
	.short	2
	.byte	112
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc20:
.set Lset386, Ltmp53-Lfunc_begin0
	.quad	Lset386
.set Lset387, Ltmp68-Lfunc_begin0
	.quad	Lset387
	.short	2
	.byte	136
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc21:
.set Lset388, Ltmp48-Lfunc_begin0
	.quad	Lset388
.set Lset389, Ltmp51-Lfunc_begin0
	.quad	Lset389
	.short	2
	.byte	122
	.byte	0
.set Lset390, Ltmp189-Lfunc_begin0
	.quad	Lset390
.set Lset391, Ltmp195-Lfunc_begin0
	.quad	Lset391
	.short	2
	.byte	122
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc22:
.set Lset392, Ltmp57-Lfunc_begin0
	.quad	Lset392
.set Lset393, Ltmp141-Lfunc_begin0
	.quad	Lset393
	.short	2
	.byte	113
	.byte	0
.set Lset394, Ltmp198-Lfunc_begin0
	.quad	Lset394
.set Lset395, Lfunc_end0-Lfunc_begin0
	.quad	Lset395
	.short	2
	.byte	113
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc23:
.set Lset396, Ltmp56-Lfunc_begin0
	.quad	Lset396
.set Lset397, Ltmp139-Lfunc_begin0
	.quad	Lset397
	.short	2
	.byte	134
	.byte	0
.set Lset398, Ltmp198-Lfunc_begin0
	.quad	Lset398
.set Lset399, Lfunc_end0-Lfunc_begin0
	.quad	Lset399
	.short	2
	.byte	134
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc24:
.set Lset400, Ltmp56-Lfunc_begin0
	.quad	Lset400
.set Lset401, Ltmp140-Lfunc_begin0
	.quad	Lset401
	.short	2
	.byte	135
	.byte	0
.set Lset402, Ltmp198-Lfunc_begin0
	.quad	Lset402
.set Lset403, Lfunc_end0-Lfunc_begin0
	.quad	Lset403
	.short	2
	.byte	135
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc25:
.set Lset404, Ltmp59-Lfunc_begin0
	.quad	Lset404
.set Lset405, Ltmp141-Lfunc_begin0
	.quad	Lset405
	.short	2
	.byte	115
	.byte	0
.set Lset406, Ltmp198-Lfunc_begin0
	.quad	Lset406
.set Lset407, Lfunc_end0-Lfunc_begin0
	.quad	Lset407
	.short	2
	.byte	115
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc26:
.set Lset408, Ltmp58-Lfunc_begin0
	.quad	Lset408
.set Lset409, Ltmp138-Lfunc_begin0
	.quad	Lset409
	.short	2
	.byte	131
	.byte	0
.set Lset410, Ltmp198-Lfunc_begin0
	.quad	Lset410
.set Lset411, Lfunc_end0-Lfunc_begin0
	.quad	Lset411
	.short	2
	.byte	131
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc27:
.set Lset412, Ltmp58-Lfunc_begin0
	.quad	Lset412
.set Lset413, Ltmp139-Lfunc_begin0
	.quad	Lset413
	.short	2
	.byte	133
	.byte	0
.set Lset414, Ltmp198-Lfunc_begin0
	.quad	Lset414
.set Lset415, Lfunc_end0-Lfunc_begin0
	.quad	Lset415
	.short	2
	.byte	133
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc28:
.set Lset416, Ltmp61-Lfunc_begin0
	.quad	Lset416
.set Lset417, Ltmp141-Lfunc_begin0
	.quad	Lset417
	.short	2
	.byte	116
	.byte	0
.set Lset418, Ltmp198-Lfunc_begin0
	.quad	Lset418
.set Lset419, Lfunc_end0-Lfunc_begin0
	.quad	Lset419
	.short	2
	.byte	116
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc29:
.set Lset420, Ltmp60-Lfunc_begin0
	.quad	Lset420
.set Lset421, Ltmp141-Lfunc_begin0
	.quad	Lset421
	.short	2
	.byte	128
	.byte	0
.set Lset422, Ltmp198-Lfunc_begin0
	.quad	Lset422
.set Lset423, Lfunc_end0-Lfunc_begin0
	.quad	Lset423
	.short	2
	.byte	128
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc30:
.set Lset424, Ltmp60-Lfunc_begin0
	.quad	Lset424
.set Lset425, Ltmp141-Lfunc_begin0
	.quad	Lset425
	.short	2
	.byte	119
	.byte	0
.set Lset426, Ltmp198-Lfunc_begin0
	.quad	Lset426
.set Lset427, Lfunc_end0-Lfunc_begin0
	.quad	Lset427
	.short	2
	.byte	119
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc31:
.set Lset428, Ltmp63-Lfunc_begin0
	.quad	Lset428
.set Lset429, Ltmp141-Lfunc_begin0
	.quad	Lset429
	.short	2
	.byte	117
	.byte	0
.set Lset430, Ltmp198-Lfunc_begin0
	.quad	Lset430
.set Lset431, Lfunc_end0-Lfunc_begin0
	.quad	Lset431
	.short	2
	.byte	117
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc32:
.set Lset432, Ltmp62-Lfunc_begin0
	.quad	Lset432
.set Lset433, Ltmp141-Lfunc_begin0
	.quad	Lset433
	.short	2
	.byte	125
	.byte	0
.set Lset434, Ltmp198-Lfunc_begin0
	.quad	Lset434
.set Lset435, Lfunc_end0-Lfunc_begin0
	.quad	Lset435
	.short	2
	.byte	125
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc33:
.set Lset436, Ltmp62-Lfunc_begin0
	.quad	Lset436
.set Lset437, Ltmp141-Lfunc_begin0
	.quad	Lset437
	.short	2
	.byte	127
	.byte	0
.set Lset438, Ltmp198-Lfunc_begin0
	.quad	Lset438
.set Lset439, Lfunc_end0-Lfunc_begin0
	.quad	Lset439
	.short	2
	.byte	127
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc34:
.set Lset440, Ltmp64-Lfunc_begin0
	.quad	Lset440
.set Lset441, Ltmp141-Lfunc_begin0
	.quad	Lset441
	.short	2
	.byte	123
	.byte	0
.set Lset442, Ltmp198-Lfunc_begin0
	.quad	Lset442
.set Lset443, Lfunc_end0-Lfunc_begin0
	.quad	Lset443
	.short	2
	.byte	123
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc35:
.set Lset444, Ltmp64-Lfunc_begin0
	.quad	Lset444
.set Lset445, Ltmp141-Lfunc_begin0
	.quad	Lset445
	.short	2
	.byte	122
	.byte	0
.set Lset446, Ltmp198-Lfunc_begin0
	.quad	Lset446
.set Lset447, Lfunc_end0-Lfunc_begin0
	.quad	Lset447
	.short	2
	.byte	122
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc36:
.set Lset448, Ltmp65-Lfunc_begin0
	.quad	Lset448
.set Lset449, Ltmp141-Lfunc_begin0
	.quad	Lset449
	.short	2
	.byte	118
	.byte	0
.set Lset450, Ltmp198-Lfunc_begin0
	.quad	Lset450
.set Lset451, Lfunc_end0-Lfunc_begin0
	.quad	Lset451
	.short	2
	.byte	118
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc37:
.set Lset452, Lfunc_begin1-Lfunc_begin0
	.quad	Lset452
.set Lset453, Ltmp341-Lfunc_begin0
	.quad	Lset453
	.short	1
	.byte	80
.set Lset454, Ltmp341-Lfunc_begin0
	.quad	Lset454
.set Lset455, Ltmp345-Lfunc_begin0
	.quad	Lset455
	.short	1
	.byte	99
.set Lset456, Ltmp349-Lfunc_begin0
	.quad	Lset456
.set Lset457, Lfunc_end1-Lfunc_begin0
	.quad	Lset457
	.short	1
	.byte	99
	.quad	0
	.quad	0
Ldebug_loc38:
.set Lset458, Lfunc_begin1-Lfunc_begin0
	.quad	Lset458
.set Lset459, Ltmp340-Lfunc_begin0
	.quad	Lset459
	.short	1
	.byte	81
.set Lset460, Ltmp340-Lfunc_begin0
	.quad	Lset460
.set Lset461, Ltmp348-Lfunc_begin0
	.quad	Lset461
	.short	1
	.byte	105
.set Lset462, Ltmp348-Lfunc_begin0
	.quad	Lset462
.set Lset463, Ltmp349-Lfunc_begin0
	.quad	Lset463
	.short	3
	.byte	163
	.byte	1
	.byte	81
.set Lset464, Ltmp349-Lfunc_begin0
	.quad	Lset464
.set Lset465, Lfunc_end1-Lfunc_begin0
	.quad	Lset465
	.short	1
	.byte	105
	.quad	0
	.quad	0
Ldebug_loc39:
.set Lset466, Lfunc_begin1-Lfunc_begin0
	.quad	Lset466
.set Lset467, Ltmp339-Lfunc_begin0
	.quad	Lset467
	.short	1
	.byte	82
.set Lset468, Ltmp339-Lfunc_begin0
	.quad	Lset468
.set Lset469, Ltmp347-Lfunc_begin0
	.quad	Lset469
	.short	1
	.byte	104
.set Lset470, Ltmp347-Lfunc_begin0
	.quad	Lset470
.set Lset471, Ltmp349-Lfunc_begin0
	.quad	Lset471
	.short	3
	.byte	163
	.byte	1
	.byte	82
.set Lset472, Ltmp349-Lfunc_begin0
	.quad	Lset472
.set Lset473, Lfunc_end1-Lfunc_begin0
	.quad	Lset473
	.short	1
	.byte	104
	.quad	0
	.quad	0
Ldebug_loc40:
.set Lset474, Lfunc_begin1-Lfunc_begin0
	.quad	Lset474
.set Lset475, Ltmp338-Lfunc_begin0
	.quad	Lset475
	.short	1
	.byte	83
.set Lset476, Ltmp338-Lfunc_begin0
	.quad	Lset476
.set Lset477, Ltmp347-Lfunc_begin0
	.quad	Lset477
	.short	1
	.byte	103
.set Lset478, Ltmp347-Lfunc_begin0
	.quad	Lset478
.set Lset479, Ltmp349-Lfunc_begin0
	.quad	Lset479
	.short	3
	.byte	163
	.byte	1
	.byte	83
.set Lset480, Ltmp349-Lfunc_begin0
	.quad	Lset480
.set Lset481, Lfunc_end1-Lfunc_begin0
	.quad	Lset481
	.short	1
	.byte	103
	.quad	0
	.quad	0
Ldebug_loc41:
.set Lset482, Lfunc_begin1-Lfunc_begin0
	.quad	Lset482
.set Lset483, Ltmp337-Lfunc_begin0
	.quad	Lset483
	.short	1
	.byte	84
.set Lset484, Ltmp337-Lfunc_begin0
	.quad	Lset484
.set Lset485, Ltmp346-Lfunc_begin0
	.quad	Lset485
	.short	1
	.byte	102
.set Lset486, Ltmp346-Lfunc_begin0
	.quad	Lset486
.set Lset487, Ltmp349-Lfunc_begin0
	.quad	Lset487
	.short	3
	.byte	163
	.byte	1
	.byte	84
.set Lset488, Ltmp349-Lfunc_begin0
	.quad	Lset488
.set Lset489, Lfunc_end1-Lfunc_begin0
	.quad	Lset489
	.short	1
	.byte	102
	.quad	0
	.quad	0
Ldebug_loc42:
.set Lset490, Lfunc_begin1-Lfunc_begin0
	.quad	Lset490
.set Lset491, Ltmp336-Lfunc_begin0
	.quad	Lset491
	.short	1
	.byte	85
.set Lset492, Ltmp336-Lfunc_begin0
	.quad	Lset492
.set Lset493, Ltmp348-Lfunc_begin0
	.quad	Lset493
	.short	1
	.byte	106
.set Lset494, Ltmp348-Lfunc_begin0
	.quad	Lset494
.set Lset495, Ltmp349-Lfunc_begin0
	.quad	Lset495
	.short	3
	.byte	163
	.byte	1
	.byte	85
.set Lset496, Ltmp349-Lfunc_begin0
	.quad	Lset496
.set Lset497, Lfunc_end1-Lfunc_begin0
	.quad	Lset497
	.short	1
	.byte	106
	.quad	0
	.quad	0
Ldebug_loc43:
.set Lset498, Lfunc_begin1-Lfunc_begin0
	.quad	Lset498
.set Lset499, Ltmp335-Lfunc_begin0
	.quad	Lset499
	.short	1
	.byte	86
.set Lset500, Ltmp335-Lfunc_begin0
	.quad	Lset500
.set Lset501, Ltmp343-Lfunc_begin0
	.quad	Lset501
	.short	1
	.byte	100
.set Lset502, Ltmp349-Lfunc_begin0
	.quad	Lset502
.set Lset503, Ltmp364-Lfunc_begin0
	.quad	Lset503
	.short	1
	.byte	100
.set Lset504, Ltmp364-Lfunc_begin0
	.quad	Lset504
.set Lset505, Lfunc_end1-Lfunc_begin0
	.quad	Lset505
	.short	3
	.byte	163
	.byte	1
	.byte	86
	.quad	0
	.quad	0
Ldebug_loc44:
.set Lset506, Ltmp342-Lfunc_begin0
	.quad	Lset506
.set Lset507, Ltmp343-Lfunc_begin0
	.quad	Lset507
	.short	2
	.byte	112
	.byte	0
.set Lset508, Ltmp349-Lfunc_begin0
	.quad	Lset508
.set Lset509, Ltmp350-Lfunc_begin0
	.quad	Lset509
	.short	2
	.byte	112
	.byte	0
.set Lset510, Ltmp350-Lfunc_begin0
	.quad	Lset510
.set Lset511, Lfunc_end1-Lfunc_begin0
	.quad	Lset511
	.short	3
	.byte	143
	.byte	8
	.byte	6
	.quad	0
	.quad	0
Ldebug_loc45:
.set Lset512, Ltmp351-Lfunc_begin0
	.quad	Lset512
.set Lset513, Ltmp353-Lfunc_begin0
	.quad	Lset513
	.short	2
	.byte	112
	.byte	0
.set Lset514, Ltmp353-Lfunc_begin0
	.quad	Lset514
.set Lset515, Lfunc_end1-Lfunc_begin0
	.quad	Lset515
	.short	2
	.byte	133
	.byte	0
	.quad	0
	.quad	0
Ldebug_loc46:
.set Lset516, Ltmp357-Lfunc_begin0
	.quad	Lset516
.set Lset517, Ltmp359-Lfunc_begin0
	.quad	Lset517
	.short	2
	.byte	121
	.byte	0
	.quad	0
	.quad	0
	.section	__DWARF,__debug_abbrev,regular,debug
Lsection_abbrev:
	.byte	1
	.byte	17
	.byte	1
	.byte	37
	.byte	14
	.byte	19
	.byte	5
	.byte	3
	.byte	14
	.byte	16
	.byte	6
	.byte	27
	.byte	14
	.byte	17
	.byte	1
	.byte	18
	.byte	1
	.byte	0
	.byte	0
	.byte	2
	.byte	46
	.byte	1
	.byte	17
	.byte	1
	.byte	18
	.byte	1
	.ascii	"\347\177"
	.byte	12
	.byte	64
	.byte	10
	.byte	3
	.byte	14
	.byte	39
	.byte	12
	.byte	73
	.byte	19
	.ascii	"\341\177"
	.byte	12
	.byte	0
	.byte	0
	.byte	3
	.byte	5
	.byte	0
	.byte	2
	.byte	6
	.byte	3
	.byte	14
	.byte	73
	.byte	19
	.byte	0
	.byte	0
	.byte	4
	.byte	52
	.byte	0
	.byte	2
	.byte	6
	.byte	3
	.byte	14
	.byte	73
	.byte	19
	.byte	0
	.byte	0
	.byte	5
	.byte	36
	.byte	0
	.byte	3
	.byte	14
	.byte	62
	.byte	11
	.byte	11
	.byte	11
	.byte	0
	.byte	0
	.byte	6
	.byte	15
	.byte	0
	.byte	0
	.byte	0
	.byte	7
	.byte	15
	.byte	0
	.byte	73
	.byte	19
	.byte	0
	.byte	0
	.byte	0
	.section	__DWARF,__debug_info,regular,debug
Lsection_info:
Lcu_begin0:
.set Lset518, Ldebug_info_end0-Ldebug_info_start0
	.long	Lset518
Ldebug_info_start0:
	.short	2
.set Lset519, Lsection_abbrev-Lsection_abbrev
	.long	Lset519
	.byte	8
	.byte	1
	.long	0
	.short	2
	.long	4
.set Lset520, Lline_table_start0-Lsection_line
	.long	Lset520
	.long	25
	.quad	Lfunc_begin0
	.quad	Lfunc_end1
	.byte	2
	.quad	Lfunc_begin0
	.quad	Lfunc_end0
	.byte	1
	.byte	1
	.byte	111
	.long	27
	.byte	1
	.long	719
	.byte	1
	.byte	3
.set Lset521, Ldebug_loc0-Lsection_debug_loc
	.long	Lset521
	.long	114
	.long	726
	.byte	3
.set Lset522, Ldebug_loc1-Lsection_debug_loc
	.long	Lset522
	.long	119
	.long	727
	.byte	3
.set Lset523, Ldebug_loc2-Lsection_debug_loc
	.long	Lset523
	.long	132
	.long	719
	.byte	3
.set Lset524, Ldebug_loc3-Lsection_debug_loc
	.long	Lset524
	.long	141
	.long	726
	.byte	3
.set Lset525, Ldebug_loc4-Lsection_debug_loc
	.long	Lset525
	.long	155
	.long	727
	.byte	3
.set Lset526, Ldebug_loc5-Lsection_debug_loc
	.long	Lset526
	.long	169
	.long	726
	.byte	4
.set Lset527, Ldebug_loc6-Lsection_debug_loc
	.long	Lset527
	.long	185
	.long	719
	.byte	4
.set Lset528, Ldebug_loc7-Lsection_debug_loc
	.long	Lset528
	.long	192
	.long	719
	.byte	4
.set Lset529, Ldebug_loc8-Lsection_debug_loc
	.long	Lset529
	.long	201
	.long	719
	.byte	4
.set Lset530, Ldebug_loc9-Lsection_debug_loc
	.long	Lset530
	.long	213
	.long	719
	.byte	4
.set Lset531, Ldebug_loc10-Lsection_debug_loc
	.long	Lset531
	.long	229
	.long	719
	.byte	4
.set Lset532, Ldebug_loc11-Lsection_debug_loc
	.long	Lset532
	.long	245
	.long	719
	.byte	4
.set Lset533, Ldebug_loc12-Lsection_debug_loc
	.long	Lset533
	.long	252
	.long	726
	.byte	4
.set Lset534, Ldebug_loc13-Lsection_debug_loc
	.long	Lset534
	.long	254
	.long	726
	.byte	4
.set Lset535, Ldebug_loc14-Lsection_debug_loc
	.long	Lset535
	.long	265
	.long	726
	.byte	4
.set Lset536, Ldebug_loc15-Lsection_debug_loc
	.long	Lset536
	.long	276
	.long	726
	.byte	4
.set Lset537, Ldebug_loc16-Lsection_debug_loc
	.long	Lset537
	.long	283
	.long	726
	.byte	4
.set Lset538, Ldebug_loc17-Lsection_debug_loc
	.long	Lset538
	.long	287
	.long	726
	.byte	4
.set Lset539, Ldebug_loc18-Lsection_debug_loc
	.long	Lset539
	.long	287
	.long	732
	.byte	4
.set Lset540, Ldebug_loc19-Lsection_debug_loc
	.long	Lset540
	.long	295
	.long	719
	.byte	4
.set Lset541, Ldebug_loc20-Lsection_debug_loc
	.long	Lset541
	.long	302
	.long	744
	.byte	4
.set Lset542, Ldebug_loc21-Lsection_debug_loc
	.long	Lset542
	.long	354
	.long	744
	.byte	4
.set Lset543, Ldebug_loc22-Lsection_debug_loc
	.long	Lset543
	.long	283
	.long	756
	.byte	4
.set Lset544, Ldebug_loc23-Lsection_debug_loc
	.long	Lset544
	.long	403
	.long	744
	.byte	4
.set Lset545, Ldebug_loc24-Lsection_debug_loc
	.long	Lset545
	.long	451
	.long	744
	.byte	4
.set Lset546, Ldebug_loc25-Lsection_debug_loc
	.long	Lset546
	.long	276
	.long	768
	.byte	4
.set Lset547, Ldebug_loc26-Lsection_debug_loc
	.long	Lset547
	.long	505
	.long	744
	.byte	4
.set Lset548, Ldebug_loc27-Lsection_debug_loc
	.long	Lset548
	.long	556
	.long	744
	.byte	4
.set Lset549, Ldebug_loc28-Lsection_debug_loc
	.long	Lset549
	.long	265
	.long	768
	.byte	4
.set Lset550, Ldebug_loc29-Lsection_debug_loc
	.long	Lset550
	.long	605
	.long	744
	.byte	4
.set Lset551, Ldebug_loc30-Lsection_debug_loc
	.long	Lset551
	.long	660
	.long	744
	.byte	4
.set Lset552, Ldebug_loc31-Lsection_debug_loc
	.long	Lset552
	.long	254
	.long	768
	.byte	4
.set Lset553, Ldebug_loc32-Lsection_debug_loc
	.long	Lset553
	.long	713
	.long	744
	.byte	4
.set Lset554, Ldebug_loc33-Lsection_debug_loc
	.long	Lset554
	.long	768
	.long	744
	.byte	4
.set Lset555, Ldebug_loc34-Lsection_debug_loc
	.long	Lset555
	.long	821
	.long	744
	.byte	4
.set Lset556, Ldebug_loc35-Lsection_debug_loc
	.long	Lset556
	.long	865
	.long	744
	.byte	4
.set Lset557, Ldebug_loc36-Lsection_debug_loc
	.long	Lset557
	.long	252
	.long	768
	.byte	0
	.byte	2
	.quad	Lfunc_begin1
	.quad	Lfunc_end1
	.byte	1
	.byte	1
	.byte	111
	.long	63
	.byte	1
	.long	719
	.byte	1
	.byte	3
.set Lset558, Ldebug_loc37-Lsection_debug_loc
	.long	Lset558
	.long	295
	.long	719
	.byte	3
.set Lset559, Ldebug_loc38-Lsection_debug_loc
	.long	Lset559
	.long	283
	.long	756
	.byte	3
.set Lset560, Ldebug_loc39-Lsection_debug_loc
	.long	Lset560
	.long	287
	.long	732
	.byte	3
.set Lset561, Ldebug_loc40-Lsection_debug_loc
	.long	Lset561
	.long	276
	.long	768
	.byte	3
.set Lset562, Ldebug_loc41-Lsection_debug_loc
	.long	Lset562
	.long	265
	.long	768
	.byte	3
.set Lset563, Ldebug_loc42-Lsection_debug_loc
	.long	Lset563
	.long	254
	.long	768
	.byte	3
.set Lset564, Ldebug_loc43-Lsection_debug_loc
	.long	Lset564
	.long	252
	.long	768
	.byte	4
.set Lset565, Ldebug_loc44-Lsection_debug_loc
	.long	Lset565
	.long	911
	.long	768
	.byte	4
.set Lset566, Ldebug_loc45-Lsection_debug_loc
	.long	Lset566
	.long	917
	.long	768
	.byte	4
.set Lset567, Ldebug_loc46-Lsection_debug_loc
	.long	Lset567
	.long	926
	.long	719
	.byte	0
	.byte	5
	.long	108
	.byte	5
	.byte	4
	.byte	6
	.byte	7
	.long	719
	.byte	7
	.long	737
	.byte	5
	.long	289
	.byte	7
	.byte	1
	.byte	7
	.long	749
	.byte	5
	.long	348
	.byte	5
	.byte	8
	.byte	7
	.long	761
	.byte	5
	.long	398
	.byte	5
	.byte	1
	.byte	7
	.long	773
	.byte	5
	.long	497
	.byte	4
	.byte	2
	.byte	0
Ldebug_info_end0:
	.section	__DWARF,__debug_str,regular,debug
Linfo_string:
	.asciz	"TVM"
	.asciz	"IRModule.CodeGenLLVM"
	.asciz	"."
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_"
	.asciz	"int32"
	.asciz	"args"
	.asciz	"arg_type_ids"
	.asciz	"num_args"
	.asciz	"out_ret_value"
	.asciz	"out_ret_tcode"
	.asciz	"resource_handle"
	.asciz	"A.code"
	.asciz	"LUT.code"
	.asciz	"Scales.code"
	.asciz	"LUT_Scales.code"
	.asciz	"LUT_Biases.code"
	.asciz	"C.code"
	.asciz	"C"
	.asciz	"LUT_Biases"
	.asciz	"LUT_Scales"
	.asciz	"Scales"
	.asciz	"LUT"
	.asciz	"A"
	.asciz	"uint8"
	.asciz	"dev_id"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides"
	.asciz	"int64"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape"
	.asciz	"int8"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape"
	.asciz	"float16"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape"
	.asciz	"qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides"
	.asciz	"CBits"
	.asciz	"C.global"
	.asciz	"k.outer"
	.section	__DWARF,__apple_names,regular,debug
Lnames_begin:
	.long	1212240712
	.short	1
	.short	0
	.long	2
	.long	2
	.long	12
	.long	0
	.long	1
	.short	1
	.short	6
	.long	0
	.long	1
	.long	1913440216
	.long	500817171
.set Lset568, LNames0-Lnames_begin
	.long	Lset568
.set Lset569, LNames1-Lnames_begin
	.long	Lset569
LNames0:
	.long	27
	.long	1
	.long	46
	.long	0
LNames1:
	.long	63
	.long	1
	.long	558
	.long	0
	.section	__DWARF,__apple_objc,regular,debug
Lobjc_begin:
	.long	1212240712
	.short	1
	.short	0
	.long	1
	.long	0
	.long	12
	.long	0
	.long	1
	.short	1
	.short	6
	.long	-1
	.section	__DWARF,__apple_namespac,regular,debug
Lnamespac_begin:
	.long	1212240712
	.short	1
	.short	0
	.long	1
	.long	0
	.long	12
	.long	0
	.long	1
	.short	1
	.short	6
	.long	-1
	.section	__DWARF,__apple_types,regular,debug
Ltypes_begin:
	.long	1212240712
	.short	1
	.short	0
	.long	5
	.long	5
	.long	20
	.long	0
	.long	3
	.short	1
	.short	6
	.short	3
	.short	5
	.short	4
	.short	11
	.long	0
	.long	1
	.long	2
	.long	3
	.long	4
	.long	276802045
	.long	262755061
	.long	262755162
	.long	-1284457758
	.long	2090370664
.set Lset570, Ltypes1-Ltypes_begin
	.long	Lset570
.set Lset571, Ltypes0-Ltypes_begin
	.long	Lset571
.set Lset572, Ltypes2-Ltypes_begin
	.long	Lset572
.set Lset573, Ltypes4-Ltypes_begin
	.long	Lset573
.set Lset574, Ltypes3-Ltypes_begin
	.long	Lset574
Ltypes1:
	.long	289
	.long	1
	.long	737
	.short	36
	.byte	0
	.long	0
Ltypes0:
	.long	108
	.long	1
	.long	719
	.short	36
	.byte	0
	.long	0
Ltypes2:
	.long	348
	.long	1
	.long	749
	.short	36
	.byte	0
	.long	0
Ltypes4:
	.long	497
	.long	1
	.long	773
	.short	36
	.byte	0
	.long	0
Ltypes3:
	.long	398
	.long	1
	.long	761
	.short	36
	.byte	0
	.long	0
.subsections_via_symbols
	.section	__DWARF,__debug_line,regular,debug
Lsection_line:
Lline_table_start0:
