--童妖 茶壺
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：只要这张卡在怪兽区域存在，和这张卡相同纵列的，里侧守备表示怪兽不能把表示形式变更，魔法与陷阱区域盖放的卡不能发动。
-- ②：自己主要阶段才能发动。这张卡向相邻的主要怪兽区域移动。
-- ③：怪兽区域的这张卡向其他的怪兽区域移动的场合发动。和这张卡相同纵列的其他怪兽全部变成里侧守备表示。
function c12612470.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，和这张卡相同纵列的，里侧守备表示怪兽不能把表示形式变更，魔法与陷阱区域盖放的卡不能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(c12612470.target)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_TRIGGER)
	e2:SetTargetRange(LOCATION_SZONE,LOCATION_SZONE)
	e2:SetTarget(c12612470.target2)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段才能发动。这张卡向相邻的主要怪兽区域移动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12612470,0))  --"移动"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,12612470)
	e3:SetCondition(c12612470.seqcon)
	e3:SetOperation(c12612470.seqop)
	c:RegisterEffect(e3)
	-- ③：怪兽区域的这张卡向其他的怪兽区域移动的场合发动。和这张卡相同纵列的其他怪兽全部变成里侧守备表示。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_MOVE)
	e4:SetCountLimit(1,12612470+1)
	e4:SetCondition(c12612470.poscon)
	e4:SetTarget(c12612470.postg)
	e4:SetOperation(c12612470.posop)
	c:RegisterEffect(e4)
end
-- ①效果（禁止变更表示形式）的适用对象判断：目标须为里侧守备表示且位于与自身相同的纵列
function c12612470.target(e,c)
	return c:IsPosition(POS_FACEDOWN_DEFENSE) and e:GetHandler():GetColumnGroup():IsContains(c)
end
-- ①效果（禁止发动）的适用对象判断：目标须为里侧表示的魔陷且位于与自身相同的纵列
function c12612470.target2(e,c)
	return c:IsPosition(POS_FACEDOWN) and e:GetHandler():GetColumnGroup():IsContains(c)
end
-- ②效果的发动条件：自身位于主要怪兽区（序号0~4），且左侧或右侧相邻主要怪兽区至少有1个空位
function c12612470.seqcon(e,tp,eg,ep,ev,re,r,rp)
	local seq=e:GetHandler():GetSequence()
	if seq>4 then return false end
	-- 检查自身不在最左格（序号>0）且左侧相邻主要怪兽区为空格
	return (seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1))
		-- 检查自身不在最右格（序号<4）且右侧相邻主要怪兽区为空格
		or (seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1))
end
-- ②效果的处理函数：确认自身仍与效果关联且未转移控制权、仍在主要怪兽区后，让玩家选择相邻空位并移动自身
function c12612470.seqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsControler(1-tp) then return end
	local seq=c:GetSequence()
	if seq>4 then return end
	-- 处理时再次检查左侧相邻主要怪兽区是否可用
	if (seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1))
		-- 处理时再次检查右侧相邻主要怪兽区是否可用
		or (seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1)) then
		local flag=0
		-- 若左侧相邻格可用，则在位置掩码flag中标记该格
		if seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1) then flag=bit.replace(flag,0x1,seq-1) end
		-- 若右侧相邻格可用，则在位置掩码flag中标记该格
		if seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1) then flag=bit.replace(flag,0x1,seq+1) end
		flag=bit.bxor(flag,0xff)
		-- 向己方玩家发送选择提示：“请选择要移动到的位置”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
		-- 让己方从标记的相邻主要怪兽区空位中选择1个目标格子（取反后仅允许选标记位）
		local s=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,flag)
		local nseq=0
		if s==1 then nseq=0
		elseif s==2 then nseq=1
		elseif s==4 then nseq=2
		elseif s==8 then nseq=3
		else nseq=4 end
		-- 将自身移动到选定的主要怪兽区格子序号nseq
		Duel.MoveSequence(c,nseq)
	end
end
-- ③效果的发动条件：自身移动前与移动后均在怪兽区域，且格子序号发生变化或控制者发生变化
function c12612470.poscon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=tp)
end
-- ③效果的目标怪兽过滤函数：检查怪兽是否能转为里侧表示，且位于与自身相同的纵列
function c12612470.posfilter(c,e)
	return c:IsCanTurnSet() and e:GetHandler():GetColumnGroup():IsContains(c)
end
-- ③效果的发动检查与目标设置：必发效果始终返回true，并计算同纵列可转里侧的其他怪兽以登记操作信息
function c12612470.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return true end
	-- 获取双方场上同纵列中除自身以外可转为里侧表示的怪兽组（注：此处亦直接传入 e:GetHandler() 排除，且未做关联检查）
	local g=Duel.GetMatchingGroup(c12612470.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler(),e)
	-- 设置操作信息：预计变更所获取怪兽组的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- ③效果的处理函数：获取同纵列的其他怪兽并全部变成里侧守备表示
function c12612470.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方场上同纵列中除自身以外可转为里侧表示的怪兽组；【脚本缺陷/YGO345】此处直接将 e:GetHandler() 作为排除参数传入且未校验 IsRelateToEffect；若这张卡在连锁处理途中离场又回到场上，按OCG规则应视为另一张卡，应改用 aux.ExceptThisCard(e) 排除自身
	local g=Duel.GetMatchingGroup(c12612470.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler(),e)
	-- 将获取到的同纵列其他怪兽全部变成里侧守备表示
	Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
end
