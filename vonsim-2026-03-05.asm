; name    = Formula Bhaskara 
; author  = Antivero Maria Paz, Herrera Maximiliano, Maina Maria Sol, Osuna Benjamin, Alejandro Schneider.
; date    = 2025-11-15
;; devices = screen, keyboard, pic

; Escribir un programa que implemente la solución de una Ecuación Cuadrática.
; Objetivo: Resolver ecuaciones de la forma ax^2 + bx + c = 0.
; Entrada: El programa debe solicitar al usuario los coeficientes enteros 'a', 'b' y 'c'
;para el cálculo.
; Procesamiento: Calcular el discriminante Delta = b^2 - 4ac.
; Encontrar la raíz cuadrada de Delta para determinar la naturaleza
; de las soluciones.
; Salida: Mostrar en pantalla las dos soluciones (x1 y x2).
; Caso Especial: Si la raíz cuadrada no es entera, el programa debe mostrar la
; solución en su formato simbólico (ej. (-b +/- sqrt(Delta)) / 2a).


;--------------------------- VARIABLES ---------------------------
ORG 1000h                                             ; Dirección base del bloque de datos (variables)
; Declaración de variables
NumeroA db ?                                          ; Coeficiente 'a' de la ecuación cuadrática (ax^2 + bx + c = 0)
NumeroB db ?                                          ; Coeficiente 'b' de la ecuación cuadrática
NumeroC db ?                                          ; Coeficiente 'c' de la ecuación cuadrática
ValorDis db ?                                         ; Discriminante (b^2 - 4ac)
Bcuad db ?                                            ; Almacena el resultado de b*b
X1 db ?                                               ; Solución x1 (entera)
X2 db ?                                               ; Solución x2 (entera)
FlagDen db 0                                          ; Bandera que indica el signo del denominador (2a)
RaizValor db ?                                        ; Almacena el resultado entero de la raíz cuadrada del discriminante
FlagNum1 db 0                                         ; Bandera para el signo del numerador de x1
FlagNum2 db 0                                         ; Bandera para el signo del numerador de x2
Denom2A db ?                                          ; Guarda el valor absoluto del denominador 2a
BAbs db ?                                             ; Guarda el valor absoluto de b
TempCentena db 0        	      ; Almacena el dígito de las centenas (para impresión)
TempDecena db 0	        ; Almacena el dígito de las decenas (para impresión)
TempUnidad db ? 	       ; Almacena el dígito de las unidades (para impresión)
limpiar db 12                                         ; Código ASCII 12 (limpiar pantalla)
mensajea db "Ingresar coeficiente 'a': "              ; Mensaje para solicitar el coeficiente 'a'
mensajeb db "Ingresar coeficiente 'b': "              ; Mensaje para solicitar el coeficiente 'b'
mensajec db "Ingresar coeficiente 'c': "              ; Mensaje para solicitar el coeficiente 'c'
TempSimbolo db ?                                      ; Variable temporal para almacenar un símbolo (por ejemplo '-')
SimboloRaiz db "raiz("                                ; Texto literal para imprimir "raiz("
Imaginaria db "No tiene raices reales"                ; Mensaje mostrado si el discriminante es negativo
solucion1 db "x1= "                                   ; Etiqueta para imprimir la primera solución (x1)
solucion2 db " ; x2= "                                ; Etiqueta para imprimir la segunda solución (x2)

; Consideren esto como la función main                          
ORG 2000h		; Dirección base donde comienza el código ejecutable
; MAIN
  ; SECCIÓN 1: Ingreso de datos a, b, c                           ; Primera parte: pedir los coeficientes al usuario
  ; Primero, ingreso a:                     
;--------------------------- INGRESO VARIABLES A, B y C ---------------------------                    
mov bx, offset mensajea                                         ; BX apunta al mensaje "Ingresar coeficiente 'a':"
mov dx, offset NumeroA                                          ; BX apunta a la variable NumeroA
call coeficientes

  test al, al                                                     ; Prueba si 'a' es positivo o negativo
  jns no_levanto_FlagDen                                          ; Si es positivo, salta a no_levanto_FlagDen
  ; Si a es negativo, el denominador 2a de las raíces             ; Explicación: si 'a' < 0, 2a también será negativo;
  ; Incremento FlagDen fuera de 0 para indicarlo                  ; Marca el denominador como negativo
  mov bx, [offset FlagDen]                                        ; Carga el valor actual de la bandera FlagDen
  inc bx                                                          ; Incrementa la bandera (marca que el denominador es negativo)
  mov [offset FlagDen], bx                                        ; Guarda el nuevo valor de la bandera
no_levanto_FlagDen:                                               ; Etiqueta: se llega acá si 'a' fue positivo
  call limpiar_pantalla                                           ; Limpia la pantalla antes del siguiente ingreso

; Se repite el mismo proceso para el coeficiente 'b'
  mov bx, offset mensajeb                                         ; BX apunta al mensaje "Ingresar coeficiente 'b':"
  mov dx, offset NumeroB                                          ; BX apunta a la variable NumeroB
  call coeficientes
  call limpiar_pantalla                                           ; Limpia la pantalla antes de continuar

  ; Ingreso del tercer coeficiente 'c'
  mov bx, offset mensajec                                         ; BX apunta al mensaje "Ingresar coeficiente 'c':"
  mov dx, offset NumeroC                                          ; BX apunta a la variable NumeroC
  call coeficientes
  call limpiar_pantalla
; SECCIÓN 2: cálculos matemáticos principales
;--------------------------- CALCULO DETERMINANTE ---------------------------

  ; Calculo b² = b*b. Se almacena en memoria (Bcuad)            ; Calcula el cuadrado de b y lo guarda
  mov bx, offset NumeroB                                        ; BX apunta al valor de b
  mov al, [bx]                                                  ; AL = b
  mov cl, al                                                    ; CL = b (se copia para la multiplicación)
  call Multiplicacion                                           ; Llama a la rutina de multiplicación → resultado en AH
  mov [offset Bcuad], ah                                        ; Guarda b² en la variable Bcuad

  ; Comienzo a calcular 4ac. Primero, calculo 4a. Resultado en ValorDis ; Calcula 4*a
  mov bx, offset NumeroA                                        ; BX apunta al valor de a
  mov al, [bx]                                                  ; AL = a
  mov cl, 4                                                    ; CL = 4
  call Multiplicacion                                           ; Multiplica a * 4 → resultado en AH
  mov [offset ValorDis], ah                                     ; Guarda 4a en ValorDis

  ; Tomo el valor de ValorDis y lo multiplico por c, para obtener 4ac
  mov bx, offset ValorDis		; BX apunta a 4a
  mov al,[bx]			; AL = 4a
  mov bx, offset NumeroC		; BX apunta al valor de c
  mov cl, [bx]                                                	  ; CL = c
  call Multiplicacion                                         	  ; Multiplica (4a) * c → resultado en AH
  mov [offset ValorDis], ah                                     ; Guarda 4ac en ValorDis

  ; Calculo la resta b² - 4ac. Esto completa el cálculo del determinante Δ.

  call Discriminante                                            ; Llama a la rutina que hace b² - 4ac → resultado en AH
  mov [offset ValorDis], ah                                     ; Guarda el discriminante Δ en ValorDis
  js RaizImaginaria                                             ; Si el resultado (Δ) < 0, las raíces son imaginarias. Si se prende SF = 1
  jz raizdoble                                                  ; Si el resultado es 0, hay una raíz doble (única). Si se prende ZF = 1

  ; a. Sólo podemos determinar el valor de sqrt(b² - 4ac) si la raíz es entera.  ; Introducción al cálculo de raíz entera
  ; Esto sucede cuando el discriminante es un cuadrado perfecto.                 
  ; b. Analíticamente, si Δ = b² - 4ac == r² -> sqrt(Δ) = r, donde r es un entero.
  ; c. Este algoritmo trata de calcular el valor de la raíz en sentido contrario. ; Busca el entero r tal que r² = Δ
  ; Parto de al = 1 y lo elevo al cuadrado. Si al² == Δ, entonces sqrt(Δ) = al    

  mov al, 0                                                  ; Valor inicial de la raíz posible (se incrementará dentro del bucle)
  mov dl, [offset ValorDis]                                  ; DL = discriminante Δ (b² - 4ac)

bucle_raiz: ; Defino un bucle                                           ; Bucle que busca la raíz entera del discriminante
  inc al                                                          ; Incrementa AL (prueba con el siguiente número)
  mov cl, al                                                      ; CL = AL (se duplica el valor a probar)
  mov ch, cl                                                      ; CH = CL (se guarda como referencia si resulta ser la raíz)
  call Multiplicacion                                             ; Multiplica AL * CL → AL² → resultado en AH
  cmp dl, ah                                                      ; Compara AH (AL²) con el discriminante (DL)
  jz raiz_entera                                                  ; Si son iguales → la raíz entera fue encontrada
  js RaizNoEntera                                                 ; Si AL² > Δ → la raíz no es entera → salta a RaizNoEntera
  jnz bucle_raiz                                                        ; Si no son iguales pero todavía menores, sigue probando (loop)

;  --------------------------- RAIZ ENTERA --------------------------- 
raiz_entera:                                                      ; Se ejecuta cuando AL² == Δ
  mov dh, 0                                                       ; Inicializa DH = 0 (contador para las dos soluciones)
  mov [offset RaizValor], ch                                      ; Guarda en memoria la raíz entera encontrada (√Δ)
  ; Si la raíz sqrt(Δ) es entera, puedo calcular las soluciones x1 y x2      
  ; Fórmula: x = [-b ± sqrt(Δ)] / (2a)                                       
  ; Ya tengo sqrt(Δ) en CH, ahora calculo el denominador 2a.                 
  mov bx, offset NumeroA                                          ; BX apunta al valor de 'a'
  mov al, [bx]                                                    ; AL = a
  mov cl, 2                                                       ; CL = 2
  call Multiplicacion                                             ; Multiplica a * 2 → 2a → resultado en AH

; a. 'sol' es un bucle que se ejecuta dos veces; una para cada solución (x1 y x2).
; En c/iteración, calcula el valor de una solución.
; b. La variable que controla el bucle es el registro dh, que se usa como contador
; y comienza en 0. La condición de corte es que dh llegue a 2.
; c. En la primer iteración (dh == 0):
; c.a Se ejecuta el bloque de etiqueta 'resta_raiz'
; c.b Se ejecuta el bloque 'raiz1'
; d. En la segunda iteración (dh == 1):
; d.a Se ejecuta el bloque inmediatamente posterior al *salto* a 'resta_raiz', mientras
; que 'resta_raiz' NO se ejecuta.
; d.b Se ejecuta el bloque inmediatamente posterior al *salto* a 'raiz1', mientras
; que 'raiz1' NO se ejecuta.
sol: 
  ; Calculo el término -b del numerador.
  mov bx, offset NumeroB                                         ; BX apunta a 'b'
  mov dl, [bx]                                                   ; DL = b
  neg dl                                                         ; DL = -b
 
;  Cuando DH = 0, está calculando la primera raíz (x₁).
 ; Cuando DH = 1, está calculando la segunda raíz (x₂).
  ; Cuando llega a DH = 2, sale del bucle.


  ; Nos interesa determinar los signos de los numeradores         ; Se maneja el signo de las soluciones
    cmp dh, 0                                                      ; Si es la primera iteración (dh == 0)
  jz resta_raiz                                                  ; Salta a resta_raiz en la primera iteración
  ; En la segunda iteración, determino el numerador de la segunda solución y su signo
  add dl, ch                                                     ; DL = -b + sqrt(Δ)
  test dl, dl                                                    ; Prueba si el resultado es positivo o negativo
  jns division_comun_sol                                                  ; Si es positivo, continúa
  mov bx, 1                                                      ; Si es negativo, setea el flag del numerador de X2
  mov [offset FlagNum2], bx                                      ; Guarda el flag (numerador negativo para X2)
  jmp division_comun_sol                                                 ; Salta para continuar con el flujo común
 
; En la primer iteración, determino el numerador de la primer solución y su signo    ; Bloque que maneja el caso de la primera raíz (x1)
resta_raiz:                                                                          ; Etiqueta para la primera parte del bucle 'sol'
  sub dl, ch                                   ; DL = -b - sqrt(Δ) → Numerador de la primera solución
  test dl, dl                                  ; Prueba el signo del resultado
  jns division_comun_sol                               ; Si es positivo, salta a la parte común
  mov bx, 1                                    ; Si es negativo, levanta el flag de signo del numerador de X1
  mov [offset FlagNum1], bx                    ; Guarda el flag que indica que X1 tiene numerador negativo

; Esta sección es común a ambas iteraciones (X1 y X2)                                ; Código que se ejecuta igual para ambas soluciones
division_comun_sol:                                                                           ; Etiqueta común para continuar el cálculo
  mov al, ah                                   ; AH = 2a → copia el denominador a AL
  mov cl, 0                                    ; CL = 0 → inicializa el cociente para la división
  call Division                                ; Llama a la rutina de división:
                                               ; Primera iteración: DL = -b - sqrt(Δ) → X1 = (-b - sqrt(Δ)) / 2a
                                              	 ; Segunda iteración: DL = -b + sqrt(Δ) → X2 = (-b + sqrt(Δ)) / 2a
  cmp dh, 0                                    ; Comprueba si es la primera o segunda iteración
  jz guarda_x1_repite_sol                                    ; Si es la primera (dh == 0), salta a 'raiz1'

  ; En la segunda iteración, solo guardo la solución calculada (cl) en X2            ; Guarda el resultado de X2
  mov [offset X2], cl                          ; Guarda el valor calculado de X2
  jmp fin_resolvente                           ; Salta al final del cálculo de raíces

; En la primer iteración, guardo la solución calculada (cl) en X1 e incremento dh    ; Maneja el caso de la primera raíz

guarda_x1_repite_sol:                                                                               ; Etiqueta para guardar X1
  mov [offset X1], cl                          ; Guarda el valor calculado de X1
  inc dh                                       ; Incrementa el contador DH → ahora vale 1
  cmp dh, 2                                    ; Compara si ya se hicieron ambas iteraciones
  jnz sol                                      ; Si aún no (dh != 2), repite el bucle para calcular X2

; SECCIÓN 3: Muestro las dos soluciones (x1 y x2) por pantalla          ; Tercera parte: salida de resultados
; Formato: x1 = L y x2 = R, donde los valores L y R son num. enteros     ; Muestra las raíces en pantalla
; Si el signo de la solución es negativo, imprime '-' antes del valor     ; Manejo de signos antes de mostrar valores

fin_resolvente:                                                          ; Etiqueta de inicio de la sección de impresión
  ; Imprimo la primer solución X1 (Valor entero)                         ; Muestra "x1=" en pantalla
  mov bx, offset solucion1                                               ; BX = dirección de la cadena "x1= "
  mov al, 4                                                              ; AL = cantidad de caracteres a mostrar
  int 7                                                                  ; Interrupción para imprimir el texto

mov bx, offset FlagNum1
mov cl, [bx]                ; CL = FlagNum1
mov bx, offset FlagDen
mov ch, [bx]                ; CH = FlagDen
mov bx, offset X1           ; BX apunta al valor
mov ah, [bx]                ; AL = Valor de X1

call ImprimirSol            ; Llama a la subrutina para imprimir el signo y el valor                                                                

; Imprime la segunda solución X2
  mov bx, offset solucion2                                               ; BX apunta a la cadena "x2= "
  mov al, 7                                                              ; AL = cantidad de caracteres de la etiqueta
  int 7                                                                  ; Muestra " ; x2= "

mov bx, offset FlagNum2
mov cl, [bx]                ; CL = FlagNum1
mov bx, offset FlagDen
mov ch, [bx]                ; CH = FlagDen
mov bx, offset X2           ; BX apunta al valor
mov ah, [bx]                ; AL = Valor de X1                                      

call ImprimirSol            ; Llama a la subrutina para imprimir el signo y el valor  

hlt                                                                      ; Fin del programa (si las raíces fueron enteras)

;--------------------------- RAIZ IMAGINARIA ---------------------------
; Si el discriminante es negativo (Línea ~96), las soluciones no son reales        ; Caso Δ < 0 → raíces imaginarias
; No las calculo, muestro un mensaje de "error"                                    ; Solo imprime un mensaje de aviso
RaizImaginaria:                                                                    ; Etiqueta para manejar raíces complejas  
mov bx, offset Imaginaria                    ; BX apunta al mensaje "No tiene raíces reales"
  mov al, 22                                   ; AL = longitud del mensaje (22 caracteres)
  int 7                                        ; Muestra el mensaje por pantalla
  int 0                                        ; Llama a la interrupción 0 (termina ejecución)
  hlt                                          ; Detiene el programa si las raíces no son reales



; Si el discriminante era cero (Línea ~96), la solución es única                   ; Caso Δ = 0 → raíz doble o única
;--------------------------- RAIZ DOBLE ---------------------------
raizdoble:                                                                          ; Etiqueta para manejar el caso de una sola raíz
  mov bx, offset NumeroB                       ; BX apunta al valor de b
  mov dl, [bx]                                 ; DL = b
  neg dl                                       ; DL = -b
  test dl, dl                                  ; Prueba el signo de -b
  jns continua                                 ; Si es positivo, salta
  mov bx, 1                                    ; Si es negativo, prepara el flag
  mov [offset FlagNum1], bx                    ; Guarda flag de numerador negativo

continua:                                                                            ; Continúa el cálculo de la raíz única
  mov bx, offset NumeroA                       ; BX apunta al valor de a
  mov al, [bx]                                 ; AL = a
  mov cl, 2                                    ; CL = 2
  call Multiplicacion                          ; Multiplica a * 2 → 2a (denominador)
  mov al, ah                                   ; AL = 2a
  mov cl, 0                                    ; CL = 0 (prepara divisor)
  call Division                                ; Calcula (-b) / (2a)
  mov [offset X1], cl                          ; Guarda la raíz en X1

  mov bx, offset solucion1                     ; BX apunta a la cadena "x1= "
  mov al, 4                                    ; AL = cantidad de caracteres del texto
  int 7                                        ; Imprime "x1="

  mov bx, offset FlagNum1
mov cl, [bx]                ; CL = FlagNum1
mov bx, offset FlagDen
mov ch, [bx]                ; CH = FlagDen
mov bx, offset X1           ; BX apunta al valor
mov ah, [bx]                ; AL = Valor de X1                                      
call ImprimirSol            ; Llama a la subrutina para imprimir el signo y el valor 

  hlt                                         ; Finaliza el programa (caso de una sola raíz real)

;--------------------------- RAIZ NO ENTERA ---------------------------
RaizNoEntera:                                 ; Caso en que la raíz cuadrada del discriminante no es entera
    mov al, [offset NumeroA]                    ; AL = valor de 'a'
  mov cl, 2                                   ; CL = 2 → se usará para calcular 2a (denominador)
  call Multiplicacion                         ; Llama a la rutina que hace a * 2 → resultado en AH
  mov [offset Denom2A], ah                    ; Guarda el resultado (2a) en la variable Denom2A
mov al, [offset NumeroB]   ; Carga en AL el valor almacenado en la variable NumeroB
test al, al                 ; Realiza una operación AND entre AL y AL para probar el signo (afecta las banderas, no modifica AL)
jns bAbsoluto               ; Si el número no es negativo (Sign = 0), salta a la etiqueta bAbsoluto
neg al                      ; Si el número es negativo, cambia su signo (AL = -AL)
bAbsoluto:                  ; Etiqueta de destino
mov [offset BAbs], al       ; Guarda en la variable BAbs el valor absoluto del número

;  imprime x1 = (-b - raiz(Delta)) / (2a)
mov bx, offset solucion1   ; Carga en BX la dirección del mensaje "solucion1"
mov al, 4                  ; Función 4 de la interrupción 7: imprimir cadena
int 7                      ; Llama a la interrupción para mostrar el texto

mov dh, '-'                   ; Carga en DL el código ASCII de '-' (signo menos)
call imprime_sol_irracional

; imprime x2 = (-b + raiz(Delta)) / (2a)

mov bx, offset solucion2     ; Carga en BX la dirección del mensaje "solucion2"
mov al, 7                    ; Función 7 de la interrupción 7: imprimir cadena
int 7                        ; Muestra el texto correspondiente a la solución x2
mov dh, '+'                   ; Carga en DL el código ASCII de '-' (signo menos)
call imprime_sol_irracional

  hlt  	 ; Fin del programa si la raíz no es entera.
      ; Fin de la "función main"

    ;  --------------------------- FUNCIONES ---------------------------
Discriminante: 
; Resuelve la resta b² - 4ac
; Registros usados: ax, bx
; Salida: Resultado en ah
  mov bx, offset Bcuad        ; Carga en BX la dirección de Bcuad
  mov ah, [bx]                ; Mueve el valor de Bcuad a AH
  mov bx, offset ValorDis     ; Carga en BX la dirección de ValorDis
  mov al, [bx]                ; Mueve el valor de ValorDis a AL
  sub ah, al                  ; Resta ValorDis a Bcuad, resultado queda en AH
  ret                          ; Retorna de la subrutina


Division:
test dl, dl          ; Verifica si DL (dividendo) es negativo (actualiza banderas)
jns al_neg           ; Si DL no es negativo, salta a al_neg
neg dl               ; Si DL es negativo, lo convierte a positivo
al_neg:
test al, al          ; Verifica si AL (divisor) es negativo
jns loop_div          ; Si AL no es negativo, salta a loop_div
neg al               ; Si AL es negativo, lo convierte a positivo
loop_div:
sub dl, al           ; Resta AL (divisor) de DL (dividendo)
inc cl               ; Incrementa CL (contador de veces que AL cabe en DL)
cmp dl, al            ; Compara DL con 0
jns loop_div          ; Si DL ≠ 0, repite el bucle
ret                  ; Retorna de la subrutina con el resultado en CL


IngresarConSigno:
int 6                    ; Llama a la interrupción para leer un carácter desde teclado
mov al, 1                ; Prepara función de impresión de carácter
int 7                    ; Imprime el carácter ingresado
mov al, [bx]             ; Carga el carácter leído desde la dirección apuntada por BX
cmp al, '-'              ; Compara AL con '-' para verificar si el número es negativo
jnz positivo_ingreso     ; Si no es '-', salta a positivo_ingreso
int 6                    ; Si es '-', lee el siguiente carácter (el dígito)
mov al, 1                ; Prepara función de impresión de carácter
int 7                    ; Imprime el dígito ingresado
mov al, [bx]             ; Carga el dígito leído
sub al, '0'              ; Convierte de ASCII a valor numérico
neg al                   ; Cambia el signo → AL = valor negativo
ret                      ; Retorna con AL conteniendo el número negativo

positivo_ingreso:
sub al, '0'              ; Convierte de ASCII a valor numérico si es positivo
ret                      ; Retorna con AL conteniendo el número positivo


Multiplicacion:
push dx                  ; Guarda DX en la pila para preservar los flags y valores
mov dh, 0                ; Inicializa DH como bandera para el signo de C
mov dl, 0                ; Inicializa DL como bandera para el signo de A
mov ah, 0                ; Inicializa AH en 0, será el acumulador del resultado

test cl, cl              ; Analiza el signo de A (CL)
jns al_sig               ; Si CL >= 0, salta a al_sig
neg cl                   ; Si CL < 0, convierte a valor absoluto
mov dl, 1                ; Marca la bandera de signo de A como negativa
al_sig:
test al, al              ; Analiza el signo de C (AL)
jns loop_mul           ; Si AL >= 0, salta a continua2
neg al                   ; Si AL < 0, convierte a valor absoluto
mov dh, 1                ; Marca la bandera de signo de C como negativa

loop_mul:               ; Multiplicación por sumas sucesivas
add ah, al               ; Suma AL al acumulador AH
dec cl                   ; Decrementa CL (contador de veces a sumar)
cmp cl, 0                ; Compara CL con 0
jnz loop_mul            ; Si CL ≠ 0, repite el bucle

cmp dl, dh              ; Compara las banderas de signo de A (DL) y C (DH)
jz finmul               ; Si ambas son iguales, el resultado será positivo, salta a finmul
neg ah                  ; Si las banderas son diferentes, cambia el signo del resultado (AH = -AH)

finmul:
pop dx                  ; Restaura DX
ret                     ; Retorna de la subrutina


limpiar_pantalla:
mov bx, offset limpiar  ; Carga en BX la dirección del mensaje/acción de limpiar pantalla
mov al, 1               ; Función 1 de la interrupción 7: imprimir carácter o ejecutar acción
int 7                   ; Llama a la interrupción para limpiar pantalla
ret                     ; Retorna de la subrutina
  

ImprimirDigitos:
    push ax             ; Guardar registros que serán modificados
    push bx
    push cx
    push dx
    
    ; AL (entrada) contiene el número binario a imprimir (0-255)
    mov dl, al          ; DL = número a dividir (dividendo)
    mov bh, 0           ; BH = Bandera de CERO LIDER (0: no se ha impreso nada > 0, 1: ya se imprimió algo)
                        ; Eliminamos el uso de CH como bandera y como valor de raíz.
    
    ; ------------------- 1. CALCULO DE CENTENAS -------------------
    mov al, 0           ; AL será el contador de centenas (cociente)
loop_div100:
    cmp dl, 100         ; Compara DL con 100
    js imprimir_centena ; Si DL < 100, termina el cálculo de centenas
    sub dl, 100         ; DL = DL - 100
    inc al              ; Incrementa el cociente (centenas)
    jmp loop_div100

imprimir_centena:
    cmp al, 0           ; ¿El número tenía 100 o más?
    jz calculo_decenas  ; Si AL=0 (No hay centena), salta.

    ; Si hay centena (AL > 0), la imprimimos y levantamos la bandera BH.
    mov bh, 1           ; BH = 1 (Levanta bandera: Ya imprimimos un dígito > 0)
    push ax             ; Guarda AX
    add al, '0'         ; Convierte la centena a ASCII
    mov [offset TempCentena], al
    mov bx, offset TempCentena
    mov al, 1
    int 7               ; Imprime la centena
    pop ax              ; Restaura AX (AL=cociente)

    ; ------------------- 2. CALCULO DE DECENAS -------------------
calculo_decenas:
    mov cl, 0           ; CL será el contador de decenas (cociente)
loop_div10:
    cmp dl, 10          ; Compara el resto (DL) con 10
    js imprimir_decena  ; Si DL < 10, termina el cálculo de decenas
    sub dl, 10          ; DL = DL - 10
    inc cl              ; Incrementa el cociente (decenas)
    jmp loop_div10

imprimir_decena:
    cmp cl, 0           ; ¿Hay decena (CL > 0)?
    jnz dec_imprimir    ; Si CL > 0, imprime.
    cmp bh, 1           ; ¿Ya se imprimió una centena (BH=1)?
    jz dec_imprimir     ; Si BH=1, imprime el '0' (ej. en 105 o 20).
    jmp imprimir_unidad ; Si CL=0 y BH=0 (ej. número 5), salta a unidades.

dec_imprimir:
    mov bh, 1           ; Levanta bandera, se va a imprimir algo
    push ax             ; Guarda AX
    mov ah, cl          ; AH = decena (valor numérico)
    add ah, '0'         ; Convierte la decena a ASCII
    mov [offset TempDecena], ah
    mov bx, offset TempDecena
    mov al, 1
    int 7               ; Imprime la decena
    pop ax              ; Restaura AX

    ; ------------------- 3. CALCULO Y IMPRESIÓN DE UNIDADES -------------------
imprimir_unidad:
    cmp bh, 0           ; ¿No se imprimió ni centena ni decena? (ej. número 5)
    jz unidad_final     ; Si BH=0, imprime la unidad (el único dígito).

    ; Si el número era 0, la bandera BH nunca se levanta. Hay que forzar la impresión si es 0.
    cmp dl, 0           ; Comprueba si la unidad es 0.
    jnz unidad_final    ; Si es > 0, imprime.
    ; Si el código llega aquí, el número de origen era 0, 10, 20, 100, etc.

unidad_final:
    mov al, 1           ; Restaurar la función 1 de int 7
    mov ah, dl          ; AH = unidad (resto final en DL)
    add ah, '0'         ; Convierte la unidad a ASCII
    mov [offset TempUnidad], ah
    mov bx, offset TempUnidad
    int 7               ; Imprime la unidad

    pop dx              ; Restaurar registros
    pop cx
    pop bx
    pop ax
    ret


imprime_sol_irracional:
push ax
push bx
push cx
push dx
;  IMPRIME -b 
mov al, [offset NumeroB]   ; Carga en AL el valor de b
neg al                     ; Cambia el signo de b → AL = -b
mov cl, al                 ; Guarda temporalmente -b en CL
test al, al                ; Verifica el signo de AL (afecta las banderas, no cambia el valor)
jns Imprime_X1             ; Si -b es positivo (Sign = 0), salta a la etiqueta Imprime_X1 (no imprime signo)

mov dl, '-'                  ; Carga en DL el código ASCII de '-' (45 decimal)
mov [offset TempSimbolo], dl	 ; Guarda el símbolo '-' en la variable temporal TempSimbolo
mov bx, offset TempSimbolo   ; Carga en BX la dirección de TempSimbolo
mov al, 1                    ; Función 1 de la interrupción 7: imprimir carácter
int 7                        ; Si -b es negativo, imprime el signo '-'
mov al, cl                   ; Restaura el valor de -b desde CL
neg al                       ; Convierte -b a su valor absoluto (AL = |-b|)


Imprime_X1:	  
mov ah, al                      ; Mueve |-b| a AH
add ah, '0'                     ; Convierte el valor numérico a su código ASCII 
mov [offset TempUnidad], ah     ; Guarda el carácter ASCII en la variable temporal TempUnidad
mov bx, offset TempUnidad       ; Carga en BX la dirección de TempUnidad
mov al, 1                       ; Función 1 de la interrupción 7: imprimir carácter
int 7                           ; Imprime el dígito correspondiente a |-b|

; Imprime el signo de la raíz
mov [offset TempSimbolo], dh	 ; Guarda '-' en la variable temporal TempSimbolo
mov bx, offset TempSimbolo 	  ; Carga en BX la dirección de TempSimbolo
mov al, 1                    ; Función 1 de la interrupción 7: imprimir carácter
int 7                        ; Imprime el signo '-'

  ; Imprimo el "símbolo" de la raíz
  mov bx, offset SimboloRaiz   	; Cadena "raiz("
  mov al, 5
  int 7

  ; Imprimo el valor del discriminante (Hasta 3 digitos). 
  mov al, [offset ValorDis]
  call ImprimirDigitos 

 mov dl, ')'                  ; Carga en DL el código ASCII de ')' (41 decimal)
mov [offset TempSimbolo], dl 	; Guarda ')' en la variable temporal TempSimbolo
mov bx, offset TempSimbolo 		  ; Carga en BX la dirección de TempSimbolo
mov al, 1                    ; Función 1 de la interrupción 7: imprimir carácter
int 7                        ; Imprime ')'

mov dl, '/'                   ; Carga en DL el código ASCII de '/' (47 decimal)
mov [offset TempSimbolo], dl 	; Guarda '/' en la variable temporal TempSimbolo
mov bx, offset TempSimbolo 		  ; Carga en BX la dirección de TempSimbolo
mov al, 1                    ; Función 1 de la interrupción 7: imprimir carácter
int 7                        ; Imprime '/'

  mov al, [offset Denom2A]		;carga el valor del denomiandor
  test al, al			;verifica el signo del denominador
  jns denom1			;si el denomiandor es positivo, salta
  mov dl, '-'			;si el denomiandor es negativo imprime el signo ‘-‘
  mov [offset TempSimbolo], dl
  mov bx, offset TempSimbolo
  mov al, 1
  int 7
  mov al, [offset Denom2A]
  neg al 			;convierte el denominador a un numero positivo
denom1:
  call ImprimirDigitos		;imprimo el denominador
pop ax
pop bx
pop cx
pop dx
ret

coeficientes:
push bx
push dx
mov al, 26                                                      ; AL = cantidad de caracteres del mensaje
int 7    
mov bx, dx; Interrupción para mostrar el texto en pantalla
call IngresarConSigno                                           ; Llama a la rutina que lee el número (permite signo)
mov [bx], al                                                    ; Guarda el valor leído (en AL) dentro de NumeroA
pop bx
pop dx
ret

ImprimirSol:
    push ax             ; Guardar registros que serán modificados
    push bx
    push dx

    ; 1. Comparar signos (FlagNum en CL, FlagDen en CH)
    cmp cl, ch          ; Compara FlagNum con FlagDen
    jz sol_positiva     ; Si son iguales (positivo), salta

    ; 2. Imprimir el signo negativo '-'
    mov dl, '-'         ; 45 = código ASCII de '-'
    mov [offset TempSimbolo], dl
    mov bx, offset TempSimbolo
    mov al, 1           ; Usar DH para la longitud de la cadena (1)
    int 7               ; Imprime '-'

sol_positiva:
    ; 3. Imprimir el valor de la raíz (Valor en AL, longitud 1)
    add ah, '0'         ; Convierte el valor binario a ASCII
    mov [offset TempUnidad], ah ; Usar TempUnidad para guardar el dígito ASCII
    mov bx, offset TempUnidad
    mov al, 1           ; DH = 1 (un solo dígito)
    int 7               ; Imprime el valor en pantalla
    
    pop dx              ; Restaurar registros
    pop bx
    pop ax
    ret
END                         ; Fin del programa