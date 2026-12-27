--フォトン・サテライト
-- 效果：
-- 1回合1次，选择这张卡以外的自己场上1只名字带有「光子」的怪兽才能发动。选择的怪兽和这张卡变成各自等级合计的等级。
function c63223260.initial_effect(c)
	-- 1回合1次，选择这张卡以外的自己场上1只名字带有「光子」的怪兽才能发动。选择的怪兽和这张卡变成各自等级合计的等级。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63223260,0))  --"等级变化"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetTarget(c63223260.target)
	e1:SetOperation(c63223260.operation)
	c:RegisterEffect(e1)
end
-- 定义取对象过滤函数filter：表侧表示、字段为「光子」（0x55）且等级在1以上的怪兽
function c63223260.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x55) and c:IsLevelAbove(1)
end
-- 效果目标函数target：校验并从自己场上选择这张卡以外的1只满足filter的「光子」怪兽作为对象
function c63223260.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【静态诊断 YGO304 - 真实脚本缺陷】卡文要求「选择这张卡以外的自己场上1只名字带有『光子』的怪兽」，同函数 IsExistingTarget 和 SelectTarget 均已排除 e:GetHandler()，但此处的对象转移校验 if chkc then 漏写了 chkc~=e:GetHandler()。若连锁暗迁士等变更对象的效果，可能非法将对象转移到这张卡自身，应补上 and chkc~=e:GetHandler()
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c63223260.filter(chkc) end
	-- 发动合法性检查：自己场上是否存在至少1只除自身（e:GetHandler()）外满足filter且可成为对象的「光子」怪兽
	if chk==0 then return Duel.IsExistingTarget(c63223260.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己场上选择除自身（e:GetHandler()）外1只满足filter的「光子」怪兽作为对象
	Duel.SelectTarget(tp,c63223260.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果处理函数operation：若这张卡与对象怪兽都仍表侧表示且与效果关联，则将两只怪兽的等级都变为两者当前等级之和
function c63223260.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local lv=c:GetLevel()+tc:GetLevel()
		-- 选择的怪兽和这张卡变成各自等级合计的等级。（创建不可被无效、重置为RESET_EVENT+RESETS_STANDARD的EFFECT_CHANGE_LEVEL效果并克隆分别注册给自身与tc）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		tc:RegisterEffect(e2)
	end
end
