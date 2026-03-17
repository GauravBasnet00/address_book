#!/bin/bash

#Enable below for the debugging purpose
#set -o xtrace
#set -o verbose

RECORD_FILE="./files/user_records.dat"
TEMP_FILE="./files/temp.dat"

file_check(){
	clear
	if [[ ! -d "${RECORD_FILE%/*.*}" ]]; then
		#${RECORD_FILE%/*.*} removes the filename
		mkdir "${RECORD_FILE%/*.*}"
	fi
	if [[ -f "$RECORD_FILE" ]]; then
		echo "Record file found"
	else
		echo 
		echo "Record file not found"
		echo "Creating one..."
		touch "$RECORD_FILE"
		if [[ $? -eq 0 ]]; then
			echo 
			echo "File created Sucessfully"
		else
			echo 
			echo "Error occured file can't be created"
			echo "Forceful termination"
			exit
		fi
	fi
}


check_validity(){
	index=$1
	value=$2
	while read line; do 
		array=($line)
		echo "$value is ${array[index]} in $index}"
		if [[ ${array[$index]} == $value ]]; then
			return 1
		fi
	done < "$RECORD_FILE"
	return 0
}

add_record(){
	clear
	echo "Enter the following user credents"
	echo 
	read -p "Enter user name : " name
	read -p "Enter user address : " address
	read -p "Enter user email address : " email
	read -p "Enter user phone number : " number
	echo "Email verif"
	if [[ ( -z $name ) || ( -z $address ) || ( -z $email ) || ( -z $number ) ]]; then
		echo "Some fields are left blank, Please fill it"
		read -s -p "Press Enter to continue ..."
		return 1
	fi

	check_validity 2 $email
	email_val=$?
	
	if [[ $email_val -eq 1 ]]; then
		echo "$email already exists, Use new one"
		read -s -p "Press Enter to continue ..."
		return 1
	fi
	
	echo "Number verif"
	check_validity 3 $number
	number_val=$?
		
	if [[ $number -eq 1 ]]; then
		echo "$number is already in use please add new one"
		read -s -p "Press Enter to continue ..."
		return 1
	fi	

	echo "$name $address $email $number">> "$RECORD_FILE"
}

display_records(){
	echo
	clear 
	echo "Displaying all the user records : "
	echo 
	if [[ ! -s $RECORD_FILE ]]; then
		echo "File is empty add record first"
	else 	
		
		printf "\n%20s | %20s | %20s | %10s" "Name" "Address" "Email" "Contact-NO"
		while read line; do 
			printf "\n%20s | %20s | %20s | %10s\n" $line
		done < $RECORD_FILE
	fi
	read -p "Press any key to continue" temp
}

select_record(){
	echo "I am in select record"
	if [[ ! -s $RECORD_FILE ]]; then
		echo "File is emptyy add record first"
		main
	else
		index=0
		while read line; do 
			echo $index $line
			index=$(( $index + 1 ))
		done < $RECORD_FILE;
		read -p "Enter the index " number
	fi
	if [[ ! (($number -ge 0) && ($number -lt $index)) ]]; then
		clear
		echo "Index not in range , avoiding operation"
		read -s -p "Press enter to continue" temp
		main
	fi	
	read -s -p "Press enter to continue" temp
	return $number
}

check_empty(){
	v1=$1 
	v2=$2
	if [[ ! -z $v1 ]]; then
		echo "$1"
	else
		echo "$2"
	fi
}


search_by_name(){
	echo 
	clear
	echo "Welcome to search by name section"
	read -p "Enter the naem to search : " s_name
	printf "\n%20s %20s %20s %10s\n" "Name" "Address" "Email" "Contact"
	
	count=0
	while read line; do 
		read o_name o_other <<< $line
		if [[ "${s_name,,}" == "${o_name,,}" ]]; then
			printf "%20s %20s %20s %10s\n" $o_name $o_other
			count=$(( $count + 1))
		fi
	done < "$RECORD_FILE"
	if [[ $count -eq 0 ]]; then
		echo "No record found"
	fi
	echo 
	read -s -p "Press Enter to continue ... " 
}

search_by_address(){
	echo 
	clear
	echo "Welcome to search by address section"
	read -p "Enter the address to search : " s_addr
	printf "\n%20s %20s %20s %10s\n" "Name" "Address" "Email" "Contact"
	
	count=0
	while read line; do 
		read o_name o_addr o_other<<< $line
		if [[ "${s_addr,,}" == "${o_addr,,}" ]]; then
			printf "%20s %20s %20s %10s\n" $o_name $o_addr $o_other
			count=$(( $count + 1))
		fi
	done < "$RECORD_FILE"
	if [[ $count -eq 0 ]]; then
		echo "No record found"
	fi
	echo 
	read -s -p "Press Enter to continue ... " 
}


search_by_email(){
	echo 
	clear
	echo "Welcome to search by email section"
	read -p "Enter the address to search : " s_email
	printf "\n%20s %20s %20s %10s\n" "Name" "Address" "Email" "Contact"
	
	count=0
	while read line; do 
		read o_name o_addr o_email o_phone<<< $line
		if [[ "${s_email,,}" == "${o_email,,}" ]]; then
			printf "%20s %20s %20s %10s\n" $o_name $o_addr $o_email $o_phone
			count=$(( $count + 1))
			break
		fi
	done < "$RECORD_FILE"
	if [[ $count -eq 0 ]]; then
		echo "No record found"
	fi
	echo 
	read -s -p "Press Enter to continue ... " 
	
}

search_by_contact_no(){
	echo 
	clear
	echo "Welcome to search by contact section"
	read -p "Enter the address to search : " s_phone
	printf "\n%20s %20s %20s %10s\n" "Name" "Address" "Email" "Contact"
	
	count=0
	while read line; do 
		read o_name o_addr o_email o_phone<<< $line
		if [[ "${s_phone}" == "${o_phone}" ]]; then
			printf "%20s %20s %20s %10s\n" $o_name $o_addr $o_email $o_phone
			count=$(( $count + 1))
			break
		fi
	done < "$RECORD_FILE"
	if [[ $count -eq 0 ]]; then
		echo "No record found"
	fi
	echo 
	read -s -p "Press Enter to continue ... " 

}

search(){
	echo 
	clear
	echo "Search records :"
	echo "1. Search by name"
	echo "2. Search by address"
	echo "3. Search by email"
	echo "4. Search by Contact no"
	read -p " Enter the choice: " choice
	
	case $choice in 
		1) search_by_name ;;
		2) search_by_address ;;
		3) search_by_email ;;
		4) search_by_contact_no ;;
		*) printf "No match found.\nReturning to main menu"
	esac
	read -s -p "Press enter to continue" temp
}
	

modify_record(){
	select_record
	index=$?
	count=0
	#duplicate the stdin such that to avoid using the file as stdin
	exec 3<&0
	> $TEMP_FILE #making temp.txt empty
	while read line; do
		read o_name o_addr o_email o_phone <<< $line
		if [[ $index -eq $count ]]; then
			echo "Record to be modified" 
			printf "\n%20s | %20s | %20s | %10s\n" $o_name $o_addr $o_email $o_phone 
			read -u 3 -p "Enter user name : " temp
			name=$(check_empty $temp $o_name)
			read -u 3 -p "Enter user address : " temp
			address=$(check_empty $temp $o_addr)
			read -u 3 -p "Enter user email address : " temp
			email=$(check_empty $temp $o_email)
			read -u 3 -p "Enter user phone number : " temp
			phone=$(check_empty $temp $o_phone)
			printf "\n%20s | %20s | %20s | %10s\n" $name $address $email $phone
			echo "$o_name $o_addr $o_email $o_phone" >> $TEMP_FILE 
		else
			echo "$o_name $o_addr $o_email $o_phone" >> temp.txt
		fi
		count=$(( $count + 1 ))
	done < $RECORD_FILE
	rm $RECORD_FILE
	mv $TEMP_FILE $RECORD_FILE
	read -p "I am end" temp
}

main(){
	clear
	echo "Welcome to the address book" 
	echo "Choose any among the following options"
	echo 
	echo "1. Add the address book entry"
	echo "2. View all the address book entry"
	echo "3. Modify all teh address book entry"
	echo "4. Search record"
	read choice
	
	case $choice in 
		1) add_record ;;
		2) display_records ;;
		3) modify_record ;;
		4) search ;;
		*) echo "Unknown choice , exiting program"; exit 
	esac
}

file_check

while true; do 
	main
done

	
