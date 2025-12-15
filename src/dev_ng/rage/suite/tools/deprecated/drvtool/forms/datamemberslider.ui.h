/****************************************************************************
** ui.h extension file, included from the uic-generated form implementation.
**
** If you wish to add, delete or rename functions or slots use
** Qt Designer which will update this file, preserving your code. Create an
** init() function in place of a constructor, and a destroy() function in
** place of a destructor.
*****************************************************************************/

void DataMemberSlider::init()
{
	layoutReady = 1;
}


void DataMemberSlider::setValue()
{

}


void DataMemberSlider::onLostFocus()
{
    setValue();
}


void DataMemberSlider::onReturnPressed()
{
	setValue();
}


bool DataMemberSlider::isBeingEdited()
{
	return lineEdit->edited() && lineEdit->hasFocus();
}


