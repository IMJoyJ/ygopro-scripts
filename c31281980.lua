--ヒール・ウェーバー
-- 效果：
-- 选择这张卡以外的自己场上表侧表示存在的1只怪兽发动。回复选择怪兽的等级×100的数值的基本分。这个效果1回合只能使用1次。
function c31281980.initial_effect(c)
	-- 选择这张卡以外的自己场上表侧表示存在的1只怪兽发动。回复选择怪兽的等级×100的数值的基本分。这个效果1回合只能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31281980,0))  --"LP回复"
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c31281980.rectg)
	e1:SetOperation(c31281980.recop)
	c:RegisterEffect(e1)
end
-- 定义①效果的对象筛选函数：筛选表侧表示且等级大于0的怪兽。
function c31281980.filter(c)
	return c:IsFaceup() and c:GetLevel()>0
end
-- 定义①效果的对象校验与目标设置函数。
function c31281980.rectg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验分支缺少自身排除（chkc~=e:GetHandler()），与卡文“选择这张卡以外”及第21/23行Duel.IsExistingTarget/SelectTarget排除自身不一致。若发动时对方连锁暗迁士等转移对象的效果，本卡自身（表侧表示且有等级）会被错误判定为合法的转移对象。正确写法应补充chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c31281980.filter(chkc) end
	-- 检查自己怪兽区是否存在除本卡外至少1只表侧表示且有等级的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c31281980.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择表侧表示的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家从自己怪兽区选择1只除本卡外满足条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c31281980.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记效果操作信息：预计使自己回复对象怪兽等级×100点基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,g:GetFirst():GetLevel()*100)
end
-- 定义①效果的结算处理函数：回复对象怪兽等级×100点基本分。
function c31281980.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 在对象仍表侧表示且与效果有联系时，以效果使自己回复该怪兽当前等级×100点基本分。
		Duel.Recover(tp,tc:GetLevel()*100,REASON_EFFECT)
	end
end
