
#!/bin/bash
 
# Archivos de datos
ADMIN_FILE="admin.txt"
CLIENTE_FILE="clientes.txt"
MASCOTAS_FILE="mascotas.txt"
ADOPCIONES_FILE="adopciones.txt"

inicializar_admin() {
    if [ ! -s "$ADMIN_FILE" ]; then
        echo "admin:admin" >> "$ADMIN_FILE"
		touch clientes.txt
		touch admin_datos.txt
		echo "001 - Perro - Rex - Macho - 5 - Juguetón - 15/03/2024" >> mascotas.txt
		echo "002 - Gato - Pelusa - Hembra - 3 - Tranquila - 10/04/2024" >> mascotas.txt
		echo "003 - Conejo - Tambor - Macho - 2 - Saltador y travieso - 01/05/2024" >> mascotas.txt
		echo "004 - Perro - Luna - Hembra - 4 - Cariñosa y tranquila - 20/06/2024" >> mascotas.txt
		echo "005 - Gato - Tom - Macho - 6 - Juguetón y curioso - 18/07/2024" >> mascotas.txt
    fi
    
    if [ ! -s "$ADOPCIONES_FILE" ]; then
        echo "001 - Perro - Rex - Macho - 5 - Juguetón - 15/03/2024 - Adoptado el 20/08/2024" >> "$ADOPCIONES_FILE"
        echo "002 - Gato - Pelusa - Hembra - 3 - Tranquila - 10/04/2024 - Adoptado el 25/08/2024" >> "$ADOPCIONES_FILE"
        echo "003 - Conejo - Tambor - Macho - 2 - Saltador y travieso - 01/05/2024 - Adoptado el 30/08/2024" >> "$ADOPCIONES_FILE"
    fi
}

login() {
	echo "Ingrese su usuario:"
	read usuario
	echo "Ingrese su contraseña:"
	read -s contrasena
 
	# Verificar si es administrador
	if grep -q "^$usuario:$contrasena$" "$ADMIN_FILE"; then
    	echo "Bienvenido administrador $usuario"
    	menu_admin
	# Verificar si es cliente
	elif grep -q "^$usuario:$contrasena$" "$CLIENTE_FILE"; then
    	echo "Bienvenido cliente $usuario"
    	menu_cliente
	else
    	echo "Credenciales incorrectas. Intente nuevamente."
    	login
	fi
}
 
menu_admin() {
	echo "Menú Administrador"
	echo "1. Registrar usuario"
	echo "2. Registrar mascota"
	echo "3. Estadísticas de adopción"
	echo "4. Salir"
	read opcion
 
	case $opcion in
    	1) registrar_usuario ;;
    	2) registrar_mascota ;;
    	3) estadisticas_adopcion ;;
    	4) exit 0 ;;
    	*) echo "Opción inválida"; menu_admin ;;
	esac
}
 
menu_cliente() {
	echo "Menú Cliente"
	echo "1. Listar mascotas disponibles"
	echo "2. Adoptar mascota"
	echo "3. Salir"
	read opcion
 
	case $opcion in
    	1) listar_mascotas ;;
    	2) adoptar_mascota ;;
    	3) exit 0 ;;
    	*) echo "Opción inválida"; menu_cliente ;;
	esac
}
 
registrar_usuario() {

    intento=0
    while true; do
        if [ $intento -eq 0 ]; then
            echo "Ingrese el nombre del usuario:"
            read nombre
        else
            echo "$mensaje o presione 0 para cancelar"
            read nombre
			if [ "$nombre" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ -z "$nombre" ]]; then
            mensaje="El nombre no puede estar vacío. Intente nuevamente"
        elif grep -q "^$nombre:" "$ADMIN_FILE" || grep -q "^$nombre:" "$CLIENTE_FILE"; then
            mensaje="El usuario $nombre ya existe. Ingrese un nombre diferente"
        else
            break
        fi

        intento=$((intento + 1))
    done

    # Validar cédula
    intento_cedula=0
    while true; do
        if [ $intento_cedula -eq 0 ]; then
            echo "Ingrese la cédula:"
            read cedula
        else
            echo "$mensajeCi o presione 0 para cancelar:"
            read cedula
			if [ "$cedula" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$cedula" =~ ^[0-9]+$ ]]; then
            if grep -q ":$cedula:" "admin_datos.txt" || grep -q ":$cedula:" "cliente_datos.txt"; then
                mensajeCi="La cédula $cedula ya está registrada. Ingrese una cédula diferente"
            else
                break
            fi
        else
            mensajeCi="La cédula debe contener solo números. Intente nuevamente"
        fi

        intento_cedula=$((intento_cedula + 1))
    done

    # Validar número de teléfono
    intento_telefono=0
    while true; do
        if [ $intento_telefono -eq 0 ]; then
            echo "Ingrese número de teléfono (solo números):"
            read telefono
        else
            echo "$mensajeTel o presione 0 para cancelar"
            read telefono
			if [ "$telefono" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$telefono" =~ ^[0-9]+$ ]]; then
            break
        else
            mensajeTel="El teléfono debe contener solo números. Intente nuevamente"
        fi

        intento_telefono=$((intento_telefono + 1))
    done

    # Validar fecha de nacimiento
    intento_nacimiento=0
    while true; do
        if [ $intento_nacimiento -eq 0 ]; then
            echo "Ingrese fecha de nacimiento (dd/mm/yyyy):"
            read nacimiento
        else
            echo "$mensajeFecha o presione 0 para cancelar:"
            read nacimiento
			if [ "$nacimiento" == "0" ];then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$nacimiento" =~ ^([0-2][0-9]|(3)[0-1])/(0[1-9]|1[0-2])/[0-9]{4}$ ]]; then
            break
        else
            mensajeFecha="Ingrese una fecha válida (dd/mm/yyyy)"
        fi

        intento_nacimiento=$((intento_nacimiento + 1))
    done

    # Validar contraseña
    intento_contrasena=0
    while true; do
        if [ $intento_contrasena -eq 0 ]; then
            echo "Ingrese la contraseña:"
            read -s contrasena
        else
            echo "$mensajePass o presione 0 para cancelar"
            read -s contrasena
			if [ "$contrasena" == "0" ];then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ ! -z "$contrasena" ]]; then
            break
        else
            mensajePass="La contraseña no puede estar vacía."
        fi

        intento_contrasena=$((intento_contrasena + 1))
    done

    # Validar tipo de usuario
    intento_tipo=0
    while true; do
        if [ $intento_tipo -eq 0 ]; then
            echo "Elija el tipo de usuario (1 para administrador, 2 para cliente):"
            read tipo
        else
            echo "$mensajeTipo o presione 0 para cancelar"
            read tipo
			if [ "$tipo" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [ "$tipo" -eq 1 ] || [ "$tipo" -eq 2 ]; then
            break
        else
            mensajeTipo="Tipo de usuario inválido. Debe ser 1 o 2."
        fi

        intento_tipo=$((intento_tipo + 1))
    done

    if [ $tipo -eq 1 ]; then
        echo "$nombre:$contrasena" >> $ADMIN_FILE
        echo "$nombre:$cedula:$telefono:$nacimiento" >> "admin_datos.txt"
    elif [ $tipo -eq 2 ]; then
        echo "$nombre:$contrasena" >> $CLIENTE_FILE
        echo "$nombre:$cedula:$telefono:$nacimiento" >> "cliente_datos.txt"
    fi

    echo -e "Usuario registrado con éxito.\n"
    menu_admin
}
 
listar_mascotas() {
	echo "Mascotas disponibles para adopción:"
	# Mostrar el número de línea con los datos de cada mascota
	nl -s ". " "$MASCOTAS_FILE"
	menu_cliente
    echo -e "\n"
}
 
listar_mascotas_adopcion() {
	echo "Mascotas disponibles para adopción:"
	nl -s ". " "$MASCOTAS_FILE"
    echo -e "\n"
}
 
adoptar_mascota() {
    listar_mascotas_adopcion
    echo "Ingrese el número identificador de la mascota que desea adoptar:"
    read id_mascota

    # Validar que el identificador sea un número entero
    if ! [[ "$id_mascota" =~ ^[0-9]+$ ]]; then
        echo "Debe ingresar un número válido."
        adoptar_mascota
        return
    fi

    # Verificar si la mascota con el identificador existe
    if ! grep -q "^$id_mascota -" "$MASCOTAS_FILE"; then
        echo "El identificador ingresado no corresponde a una mascota disponible."
        adoptar_mascota
        return
    fi

    # Obtener los datos de la mascota seleccionada
    mascota=$(grep "^$id_mascota -" "$MASCOTAS_FILE")

    echo "¿Está seguro de que desea adoptar a la mascota $mascota? (s/n)"
    read confirmacion

    if [[ "$confirmacion" == "s" || "$confirmacion" == "S" ]]; then
        # Eliminar la mascota del archivo
        sed -i "/^$id_mascota -/d" "$MASCOTAS_FILE"

        # Registrar la adopción
        echo "$mascota - $(date +%d/%m/%Y)" >> "$ADOPCIONES_FILE"
        echo -e "¡Has adoptado a $mascota!\n"
    else
        echo -e "Adopción cancelada.\n"
    fi

    menu_cliente
}
 
registrar_mascota() {
    intento_id=0
    while true; do
        if [ $intento_id -eq 0 ]; then
            echo "Ingrese el número identificador de la mascota:"
            read id
        else
            echo "$mensajeId o presione 0 para cancelar:"
            read id
            if [ "$id" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ -z "$id" ]]; then
            mensajeId="No puede estar vacío. Intente nuevamente."
        elif grep -q "^$id" "$MASCOTAS_FILE"; then
            mensajeId="El número ya existe. Ingrese uno diferente."
        else
            break
        fi

        intento_id=$((intento_id + 1))
    done

    # Validar tipo de mascota
    intento_tipo=0
    while true; do
        if [ $intento_tipo -eq 0 ]; then
            echo "Ingrese el tipo de mascota:"
            read tipo
        else
            echo "$mensajeTipo o presione 0 para cancelar:"
            read tipo
            if [ "$tipo" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ -z "$tipo" ]]; then
            mensajeTipo="No puede estar vacío. Intente nuevamente."
        else
            break
        fi

        intento_tipo=$((intento_tipo + 1))
    done

    # Validar nombre de la mascota
    intento_nombre=0
    while true; do
        if [ $intento_nombre -eq 0 ]; then
            echo "Ingrese el nombre de la mascota:"
            read nombre
        else
            echo "$mensajeNombre o presione 0 para cancelar:"
            read nombre
            if [ "$nombre" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ -z "$nombre" ]]; then
            mensajeNombre="No puede estar vacío. Intente nuevamente."
        else
            break
        fi

        intento_nombre=$((intento_nombre + 1))
    done

    # Validar sexo
    intento_sexo=0
    while true; do
        if [ $intento_sexo -eq 0 ]; then
            echo "Ingrese el sexo de la mascota (M/F):"
            read sexo
        else
            echo "$mensajeSexo o presione 0 para cancelar:"
            read sexo
            if [ "$sexo" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$sexo" == "M" || "$sexo" == "F" ]]; then
            break
        else
            mensajeSexo="El sexo debe ser M o F. Intente nuevamente."
        fi

        intento_sexo=$((intento_sexo + 1))
    done

    # Validar edad
    intento_edad=0
    while true; do
        if [ $intento_edad -eq 0 ]; then
            echo "Ingrese la edad de la mascota (número entero mayor que 0):"
            read edad
        else
            echo "$mensajeEdad o presione 0 para cancelar:"
            read edad
            if [ "$edad" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$edad" =~ ^[1-9][0-9]*$ ]]; then
            break
        else
            mensajeEdad="La edad debe ser un número entero mayor que 0."
        fi

        intento_edad=$((intento_edad + 1))
    done

    # Validar descripción
    intento_desc=0
    while true; do
        if [ $intento_desc -eq 0 ]; then
            echo "Ingrese la descripción de la mascota:"
            read descripcion
        else
            echo "$mensajeDesc o presione 0 para cancelar:"
            read descripcion
            if [ "$descripcion" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ -z "$descripcion" ]]; then
            mensajeDesc="No puede estar vacío. Intente nuevamente."
        else
            break
        fi

        intento_desc=$((intento_desc + 1))
    done

    # Validar fecha de ingreso
    intento_fecha=0
    while true; do
        if [ $intento_fecha -eq 0 ]; then
            echo "Ingrese la fecha de ingreso (dd/mm/yyyy):"
            read fecha
        else
            echo "$mensajeFecha o presione 0 para cancelar:"
            read fecha
            if [ "$fecha" == "0" ]; then
                echo "Registro cancelado."
                menu_admin
                return
            fi
        fi

        if [[ "$fecha" =~ ^([0-2][0-9]|(3)[0-1])/(0[1-9]|1[0-2])/[0-9]{4}$ ]]; then
            break
        else
            mensajeFecha="El formato de la fecha debe ser dd/mm/yyyy. Intente nuevamente"
        fi

        intento_fecha=$((intento_fecha + 1))
    done

    # Registrar la mascota
    echo "$id - $tipo - $nombre - $sexo - $edad - $descripcion - $fecha" >> "$MASCOTAS_FILE"
    echo -e "Mascota registrada con éxito.\n"
    menu_admin
}
 
estadisticas_adopcion() {

    # Total de adopciones
    total_adopciones=$(wc -l < "$ADOPCIONES_FILE")

    if [ "$total_adopciones" -eq 0 ]; then
        echo "No se han registrado adopciones."
        menu_admin
        return
    fi

    # Porcentaje de adopciones por tipo de mascota
    echo "Porcentaje de adopciones por tipo de mascota:"
    awk -F" - " '{print $2}' "$ADOPCIONES_FILE" | sort | uniq -c | while read count tipo; do
        porcentaje=$(echo "scale=2; ($count/$total_adopciones)*100" | bc)
        echo "$tipo: $porcentaje%"
    done

    # Mes con más adopciones (convertido a nombre de mes)
    awk -F" - " '{print $NF}' "$ADOPCIONES_FILE" | cut -d "/" -f 2 | sort | uniq -c | sort -nr | head -n 1 | while read count mes; do
        # Convertir número del mes a nombre del mes
        case "$mes" in
            "01") mes="Enero" ;;
            "02") mes="Febrero" ;;
            "03") mes="Marzo" ;;
            "04") mes="Abril" ;;
            "05") mes="Mayo" ;;
            "06") mes="Junio" ;;
            "07") mes="Julio" ;;
            "08") mes="Agosto" ;;
            "09") mes="Septiembre" ;;
            "10") mes="Octubre" ;;
            "11") mes="Noviembre" ;;
            "12") mes="Diciembre" ;;
        esac
        echo "Mes con más adopciones: $mes, con $count adopciones."
    done

    # Edad promedio de los animales adoptados
    total_edad=$(awk -F" - " '{sum+=$5} END {print sum}' "$ADOPCIONES_FILE")
    
    if [ -z "$total_edad" ] || [ "$total_edad" -eq 0 ]; then
        promedio_edad="0.00"
    else
        promedio_edad=$(echo "scale=2; $total_edad/$total_adopciones" | bc)
    fi

    echo -e "Edad promedio de los animales adoptados: $promedio_edad años.\n"

    menu_admin
}

inicializar_admin

login



