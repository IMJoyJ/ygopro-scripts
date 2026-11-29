--ゾンバイア
local s,id,o=GetID()
-- 初始化卡片效果，注册自身攻击宣言时自降基本分并加攻的诱发必发效果(e1)、怪兽被战破时从墓地装备并可破坏对方最高攻击力怪兽的诱发选发效果(e2)、改变装备怪兽卡名与无效其效果的装备永续效果(e3、e4)以及装备怪兽攻击宣言时触发的效果(e5)。
function s.initial_effect(c)
	-- 这张卡的攻击宣言时发动。自己失去500基本分，这张卡的攻击力上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	-- 怪兽被战斗破坏送去墓地的场合才能发动。墓地的这张卡当作装备卡使用给那只进行了战斗破坏的怪兽装备。那之后，可以选对方场上1只攻击力最高的表侧表示怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_EQUIP+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.eqcon)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
	-- 装备怪兽的卡名当作这张卡的卡名使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_CHANGE_CODE)
	e3:SetValue(id)
	c:RegisterEffect(e3)
	-- 装备怪兽的效果无效化。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_DISABLE)
	c:RegisterEffect(e4)
	-- 装备怪兽的攻击宣言时发动。装备怪兽的控制者失去500基本分，装备怪兽的攻击力上升500。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,2))
	e5:SetCategory(CATEGORY_ATKCHANGE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(s.atkcon2)
	e5:SetOperation(s.atkop2)
	c:RegisterEffect(e5)
end
-- e1的效果处理函数：使自己失去500基本分，若这张卡仍与当前连锁关联且为表侧表示，则使其攻击力上升500。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使自己(tp)的基本分减少500。
	Duel.SetLP(tp,Duel.GetLP(tp)-500)
	if not c:IsRelateToChain() or c:IsFacedown() then return end
	-- 这张卡的攻击力上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	e1:SetValue(500)
	c:RegisterEffect(e1)
end
-- e2的发动条件检查：确认因战斗破坏送去墓地的首张怪兽的破坏者(ReasonCard)仍在场上。
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetFirst():GetReasonCard():IsOnField()
end
-- e2的发动条件与目标设置函数：检查自己魔陷区是否有空位且进行战斗破坏的怪兽在场上表侧表示存在。
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=eg:GetFirst():GetReasonCard()
	-- 发动检查时，判断自己魔法与陷阱区域是否还有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and rc:IsOnField() and rc:IsFaceup() end
	-- 将进行战斗破坏的怪兽(rc)记录为当前连锁的处理对象（广义对象）。
	Duel.SetTargetCard(rc)
	-- 设置当前连锁的操作信息：将使墓地的这张卡离开墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- e2的效果处理函数：将墓地的这张卡装备给目标怪兽并附加装备限制，之后可选择破坏对方场上1只攻击力最高的表侧表示怪兽。
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() then return end
	-- 检查墓地的这张卡是否受到「王家长眠之谷」等限制墓地移动效果的影响，若受影响则中止处理。
	if not aux.NecroValleyFilter()(c) then return end
	-- 获取之前记录的待装备怪兽(tc)。
	local tc=Duel.GetFirstTarget()
	-- 若魔陷区无空位、目标怪兽里侧表示或已不与当前连锁关联、或这张卡不满足场上唯一性检查，则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() or not tc:IsRelateToChain() or not c:CheckUniqueOnField(tp) then return end
	-- 尝试将这张卡作为自己的装备卡装备给目标怪兽tc，若装备失败则中止处理。
	if not Duel.Equip(tp,c,tc) then return end
	-- 这张卡只能装备给那只进行战斗破坏的怪兽。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	e2:SetValue(s.eqlimit)
	e2:SetLabelObject(tc)
	c:RegisterEffect(e2)
	-- 检查对方怪兽区域是否存在至少1只表侧表示怪兽。
	if Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
		-- 询问自己是否选择继续执行破坏对方怪兽的效果。
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		-- 中断当前效果，使之后的破坏处理与前面的装备处理视为不同时进行。
		Duel.BreakEffect()
		-- 获取对方怪兽区域所有的表侧表示怪兽组成卡片组g。
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		local tg=g:GetMaxGroup(Card.GetAttack)
		if #tg>1 then
			-- 向自己发送“请选择要破坏的卡”的选择提示消息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 为选出的攻击力最高的怪兽sg显示被选中的动画提示。
			Duel.HintSelection(sg)
			-- 将自己选中的那1只对方怪兽以效果破坏。
			Duel.Destroy(sg,REASON_EFFECT)
		-- 若对方场上攻击力最高的表侧表示怪兽只有1只，则直接将其以效果破坏。
		else Duel.Destroy(tg,REASON_EFFECT) end
	end
end
-- 装备限制判断函数：仅允许装备给保存在LabelObject中的指定怪兽。
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- e5的发动条件检查：确认这张卡存在装备怪兽且当前正在进行攻击宣言的怪兽正是该装备怪兽。
function s.atkcon2(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 判断装备怪兽是否存在且当前攻击怪兽为该装备怪兽。
	return ec and Duel.GetAttacker()==ec
end
-- e5的效果处理函数：若装备怪兽存在且这张卡仍与当前连锁关联，使装备怪兽的控制者失去500基本分，并使装备怪兽攻击力上升500。
function s.atkop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if ec and c:IsRelateToChain() then
		-- 使装备怪兽的控制者的基本分减少500。
		Duel.SetLP(ec:GetControler(),Duel.GetLP(ec:GetControler())-500)
		-- 装备怪兽的攻击力上升500。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
	end
end
