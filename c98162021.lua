--紫炎の荒武者
-- 效果：
-- 这张卡召唤成功时，给这张卡放置1个武士道指示物（最多1个）。这张卡有武士道指示物放置的场合，这张卡的攻击力上升300。此外，1回合1次，可以把这张卡放置的武士道指示物取除，并选择场上表侧表示存在的1张可以放置武士道指示物的卡放置1个武士道指示物。
function c98162021.initial_effect(c)
	c:EnableCounterPermit(0x3)
	c:SetCounterLimit(0x3,1)
	-- 这张卡召唤成功时，给这张卡放置1个武士道指示物（最多1个）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98162021,0))  --"放置武士道指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c98162021.addct)
	e1:SetOperation(c98162021.addc)
	c:RegisterEffect(e1)
	-- 这张卡有武士道指示物放置的场合，这张卡的攻击力上升300。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(c98162021.attackup)
	c:RegisterEffect(e2)
	-- 此外，1回合1次，可以把这张卡放置的武士道指示物取除，并选择场上表侧表示存在的1张可以放置武士道指示物的卡放置1个武士道指示物。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(98162021,0))  --"放置武士道指示物"
	e3:SetCategory(CATEGORY_COUNTER)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetTarget(c98162021.addct2)
	e3:SetOperation(c98162021.addc2)
	c:RegisterEffect(e3)
end
c98162021.counter_add_list={0x3}
c98162021.mentioned_counter={
	[0x3]=true,
}
-- 定义①效果的发动检查与操作信息设置函数。
function c98162021.addct(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记本效果将放置1个武士道指示物（0x3）。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x3)
end
-- 定义①效果的处理函数：若自身仍与效果保持联系，则在自身放置1个武士道指示物。
function c98162021.addc(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x3,1)
	end
end
-- 计算②效果的攻击力加成：自身每有1个武士道指示物（0x3）攻击力上升300（因上限为1，实际为300）。
function c98162021.attackup(e,c)
	return c:GetCounter(0x3)*300
end
-- 定义③效果的取对象与发动条件检查函数：检查自身能否以效果原因取除1个武士道指示物，以及场上是否存在除自身外可放置武士道指示物的表侧卡。
function c98162021.addct2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致；若连锁期间本卡的武士道指示物先被其他效果取除变成0个，IsCanAddCounter(0x3,1) 会对自身返回 true，导致暗迁士等转对象效果可将对象非法转移至本卡自身（尽管 addc2 开头会因指示物为0提前返回而无法实际放置）。正确写法应补充 chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and chkc:IsCanAddCounter(0x3,1) end
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x3,1,REASON_EFFECT)
		-- 检查双方场上是否存在除本卡自身外可放置1个武士道指示物（0x3）的卡作为对象。
		and Duel.IsExistingTarget(Card.IsCanAddCounter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler(),0x3,1) end
	-- 向操作玩家发出选择要放置指示物的卡的界面提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
	-- 让玩家选择双方场上除本卡自身外1张可放置1个武士道指示物（0x3）的卡作为连锁对象。
	Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler(),0x3,1)
end
-- 定义③效果的处理函数：若自身仍有武士道指示物则取除1个，随后对象卡仍表侧且与效果保持联系时在其上放置1个武士道指示物。
function c98162021.addc2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetCounter(0x3)==0 then return end
	c:RemoveCounter(tp,0x3,1,REASON_EFFECT)
	-- 获取当前连锁指定的目标卡片。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		tc:AddCounter(0x3,1)
	end
end
