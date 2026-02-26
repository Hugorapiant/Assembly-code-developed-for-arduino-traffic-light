.include"m2560def.inc"

		jmp inicio	
		jmp Rint0


;------------------------------STAKCK----------------------------------------
inicio:	ldi R16,LOW(RAMEND)
		out SPL,R16
		ldi R16,HIGH(RAMEND)
		out SPH,R16       ;inicializacao da stack
		 
;-----------------DEF---PORTOS--e---INTERRUPCOES--------------------------------------------

		ldi R16,$FF		; PORTOs <OOOOOOOO> <11111111>	
		out DDRB,R16    ;Definir Porta B
	
		ldi R17,$00		; PORTOs <IIIIIIII> <00000000>		
		out DDRA,R17    ;Definir Porto A; 
		
		ldi R19,$FF		; PORTOs <OOOOOOOO> <11111111>
		out DDRC,R19	;Definir Porta C


		ldi R16,$00
		out MCUCR,R16
			
		ldi R16,$01  ;configurar a entrada da interupção  int0
		out EIMSK,R16
	
		ldi R16,$03  ; habilita quando houver transiçao de 0--->1
		sts EICRA,R16
		
		clr R20		
		clr R21
		sei 		; Habilitar Interrupcoes
;--------------------------------ESTADOS----------------------------------------


cicloST:ldi R18,8  ; 4sec
ciclo00:ldi R16,0
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo00	

		
		ldi R18,4 ; 2sec
ciclo01:ldi R16,1
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo01
		
		ldi R18,2 ; 1sec	Ciclo Transicao
ciclo02:ldi R16,2
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo02

		ldi R18,8 ; 4sec
ciclo03:ldi R16,3
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo03

		ldi R18,4 ; 2sec
ciclo04:ldi R16,4
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo04
		rcall Verif

		ldi R18,2 ; 1sec	Ciclo Transicao
ciclo05:ldi R16,5
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo05

		ldi R18,8 ; 4sec
ciclo06:ldi R16,6
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo06

		ldi R18,4 ; 2sec
ciclo07:ldi R16,7
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo07
	
		ldi R18,2 ; 1sec	Ciclo Transicao
ciclo08:ldi R16,8
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo08

		ldi R18,8 ; 4sec
ciclo09:ldi R16,9
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo09
		rcall Verif

		ldi R18,4 ; 2sec
ciclo10:ldi R16,10
		out PORTB, R16
		rcall Delay500WS
		dec R18
		brne ciclo10

		ldi R18,2 ;1sec   Ciclo Transicao
ciclo11:ldi R16,11
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne ciclo11
		rjmp cicloST

;-------------------------------PASSADEIRA-----------------------------------

Verif: 	sbis PINA,$00
		ret

		ldi R18,4 ;3sec
PassG:	ldi R16,12		
		out PORTB,R16
		rcall Delay500WS
		dec R18
		brne PassG
		

		ldi R18,2 ;1sec
PassR:	ldi R16,13
		out PORTB,R16		
		rcall Delay500WS
		dec R18
		brne PassR
		ret

;-----------------SEMAF-CRTL--VELOCIDADE---------------------------


ExcessV:	cpi R20,0   ; Se nao acionares a interrupçao ele está sempre a fazer este ciclo, ou seja 
			breq Verde  ; ou seja sempre a verde
			inc R20       ; quando acionas a interrup ja vem com R20=1, logo ja nao faz o verde
			cpi R20,7		; e vai fazer o amarelo até ser 6( vai ver esta instruçao "brlo")
			brlo Amarelo    
			cpi R20,15      ; entretanto quando R20=7 vai executar o vermelho da msm maneira até 14
			brlo Vermelho	; depois vai chegar a 15
			cpi R20,16		; quando chegar a 15 vai fazer o verde e ao fazer clear no R20 
			brne Verde      ; volta tudo ao normal ficando R20 e vai estar sempre a fazer verde
			ret 			; até haver nova interrup

Verde:		ldi R21,1
			out PORTC,R21
			clr R20
			ret

Amarelo:	ldi R21,2
			out PORTC,R21
			ret
			
Vermelho:	ldi R21,4
			out PORTC,R21
			ret	


Rint0:		cpi R20,0
			breq Load 
			cpi R20,0
			brne Regresso
						
					
Load: 		ldi R20,1
			reti		
			
Regresso: 	reti
				 
;---------------------------DELAY---0.5segundos-------------------

Delay500WS: rcall Delay500
			rcall ExcessV
			ret


Delay500:	push R16
			ldi R16,40
			
a01dj500:	call a01dr500
			dec R16
			brne a01dj500
			pop R16
			ret

a01dr500:	push R0
			clr R0
a02dj500:	call a02dr500
			dec R0
			brne a02dj500
			pop R0
			ret

a02dr500:	push R0
			clr R0
a03dj500: 	dec R0
			brne a03dj500
			pop R0
			ret
