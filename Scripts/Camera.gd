extends Camera2D



const movementSpeed = 750
var movementVector = Vector2()
#----------------------------------------------
#Переменные для движения камеры с помощью курсора
var cameraCentre = Vector2() #Сюда мы запишем координаты центра камеры.
var mousePositionGlobal = Vector2() #Сюда вот мы пихаем координаты нашего курсора
var moveEdgeX = 60 #Граница после пересечения которой курсором мы движемся по оси Х
var moveEdgeY = 60 #Граница после пересечения которой курсором мы движемся по оси У
var min_zoom = Vector2(0.5, 0.5)
var max_zoom = Vector2(2.5, 2.5)
var zoom_factor = Vector2(0.1, 0.1)
var zoom_duration = 0.2

var movementVectorY = Vector2() #Вектора для движения камеры
var movementVectorX = Vector2()

var isMovingRight = false #Значения для проверки того, вышел ли курсор за зону
var isMovingLeft = false
var isMovingUp = false
var isMovingDown = false
#----------------------------------------------

func _process(delta):
	#----------------------------------------------
	#Перемещение камеры при помощи курсора
	cameraCentre = get_screen_center_position() #Каждый фрейм проверяем местоположение центра нашей камеры
	mousePositionGlobal = get_global_mouse_position() #Каждый фрейм проверяем местоположение нашего курсора
	
	#Куча булевых переменных, хранящих информацию о том, где находится курсор относительно центра камеры
	isMovingRight = int(mousePositionGlobal.x) > (int(cameraCentre.x) + moveEdgeX)
	isMovingLeft = int(mousePositionGlobal.x) < (int(cameraCentre.x) - moveEdgeX)
	
	isMovingUp = int(mousePositionGlobal.y) < (int(cameraCentre.y) - moveEdgeY)
	isMovingDown = int(mousePositionGlobal.y) > (int(cameraCentre.y) + moveEdgeY)
	#bool(int(mousePositionGlobal.x) > (int(cameraCentre.x) + moveEdgeX))
	match true: #Свитч оператор на ось Х
		isMovingRight:
			movementVectorX = Vector2.RIGHT #Если курсор ведет направо мы сворачиваем направо
		isMovingLeft:
			movementVectorX = Vector2.LEFT #Если курсор ведет налево мы сворачиваем налево
			
	match true: #Свитч оператор на ось У
		isMovingUp:
			movementVectorY = Vector2.UP #Аналогично, но с верхом и низом
		isMovingDown:
			movementVectorY = Vector2.DOWN
	#в, которые определили при помощ
	#Считаем сумму векторои свитчей
	movementVector = movementVectorY + movementVectorX
	#Проверяем что наш вектор движения не нулевой. Ибо нормализовать нулевой вектор нельзя
	#Нормализовать вектор нам нужно чтобы скорость камеры на два направления(верхлево)
	#=
	#равно скорости на одно направление(Право)
	if movementVector.x != 0 || movementVector.y != 0 :
			movementVector = movementVector.normalized()
			global_position +=movementVector*movementSpeed*delta
			
	movementVectorY =Vector2(0, 0) #Останавливаемся
	movementVectorX =Vector2(0, 0)
	
	#----------------------------------------------
	
	#----------------------------------------------
	#WASD movement Или на случай если похуй будет
	#if Input.is_physical_key_pressed(KEY_W):
	#		upMovementVector = Vector2.UP
	#else:
	#		upMovementVector = Vector2(0, 0)
	#if Input.is_physical_key_pressed(KEY_S):
	#		downMovementVector = Vector2.DOWN
	#else:
	#		downMovementVector = Vector2(0, 0)
	#if Input.is_physical_key_pressed(KEY_D):
	#		rightMovementVector = Vector2.RIGHT
	#else:
	#		rightMovementVector = Vector2(0, 0)
	#if Input.is_physical_key_pressed(KEY_A):
	#		leftMovementVector = Vector2.LEFT
	#else:
	#		leftMovementVector = Vector2(0, 0)
	#movementVector = upMovementVector + downMovementVector + rightMovementVector + leftMovementVector
	#if movementVector.x != 0 || movementVector.y != 0 :
	#		movementVector = movementVector.normalized()
	#		global_position +=movementVector*MOVE_SPEED*delta
	#----------------------------------------------
	

func _unhandled_input(event):
	if event.is_action_pressed("zoom_in"):
		# Inside a given class, we need to either write `self._zoom_level = ...` or explicitly
		# call the setter function to use it.
		if get_zoom() <= max_zoom:
			set_zoom(get_zoom() + zoom_factor)
	if event.is_action_pressed("zoom_out"):
		if get_zoom() >= min_zoom:
			set_zoom(get_zoom() - zoom_factor)
