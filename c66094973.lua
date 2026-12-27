--トランスフォーム・スフィア
-- 效果：
-- 1回合1次，选择对方场上表侧守备表示存在的1只怪兽才能发动。丢弃1张手卡，把选择的对方怪兽当作装备卡使用只有1只给这张卡装备。这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力数值。这张卡攻击的场合，战斗阶段结束时变成守备表示。结束阶段时，这张卡的效果装备的怪兽在对方场上表侧守备表示特殊召唤。
function c66094973.initial_effect(c)
	-- 1回合1次，选择对方场上表侧守备表示存在的1只怪兽才能发动。丢弃1张手卡，把选择的对方怪兽当作装备卡使用只有1只给这张卡装备。（注：eqtg第45行与eqop第56行存在将Group直接与0比较的缺陷）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(66094973,0))  --"装备"
	e1:SetCategory(CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c66094973.eqcon)
	e1:SetTarget(c66094973.eqtg)
	e1:SetOperation(c66094973.eqop)
	c:RegisterEffect(e1)
	-- 这张卡攻击的场合，战斗阶段结束时变成守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c66094973.poscon)
	e2:SetOperation(c66094973.posop)
	c:RegisterEffect(e2)
	-- 结束阶段时，这张卡的效果装备的怪兽在对方场上表侧守备表示特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(66094973,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c66094973.spcon)
	e3:SetTarget(c66094973.sptg)
	e3:SetOperation(c66094973.spop)
	e3:SetLabelObject(e1)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数：自身当前没有装备由本卡效果带来的怪兽（未受66094973标记效果影响）
function c66094973.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsHasEffect(66094973)
end
-- 定义①效果的对象过滤函数：对方表侧守备表示且可改变控制权的怪兽
function c66094973.filter(c)
	return c:IsPosition(POS_FACEUP_DEFENSE) and c:IsAbleToChangeControler()
end
-- 定义①效果的发动检测与对象转移校验函数：检查魔陷区空位、手卡与可装备的对方表侧守备怪兽（注意第45行GetFieldGroup直接与0比较恒为true）
function c66094973.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c66094973.filter(chkc) end
	-- 【顺带检出缺陷】此处Duel.GetFieldGroup(tp,LOCATION_HAND,0)~=0直接将Group对象与数字0比较，在Lua中永远为true，无法正确检测手卡是否为空；应改为Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.GetFieldGroup(tp,LOCATION_HAND,0)~=0
		-- 检查对方怪兽区域是否存在至少1只满足条件的表侧守备表示怪兽
		and Duel.IsExistingTarget(c66094973.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要装备的对方怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家选择对方怪兽区域1只满足条件的怪兽作为装备对象
	local g=Duel.SelectTarget(tp,c66094973.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 声明本次连锁将丢弃自己1张手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- 定义装备限制回调：仅允许装备给本效果的拥有者（即这张卡自身）
function c66094973.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 定义①效果的处理函数：丢弃1张手卡并将对象怪兽作为装备卡装备给自身，同时赋予装备限制、加攻与装备标记效果（注意第56行GetFieldGroup直接与0比较恒为false）
function c66094973.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【顺带检出缺陷】此处Duel.GetFieldGroup(tp,LOCATION_HAND,0)==0直接将Group对象与数字0比较，在Lua中永远为false，手卡为空时不会正确提前返回；应改为Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)==0
	if Duel.GetFieldGroup(tp,LOCATION_HAND,0)==0 then return end
	-- 让玩家以效果原因选择并丢弃1张手卡
	Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)
	-- 获取本次连锁的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local atk=tc:GetTextAttack()
		if atk<0 then atk=0 end
		-- 将对方怪兽tc作为装备卡装备给自身（保持原表侧状态），若装备失败则返回
		if not Duel.Equip(tp,tc,c,false) then return end
		e:SetLabelObject(tc)
		-- 赋予被装备怪兽装备限制效果：仅能装备给本卡自身
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c66094973.eqlimit)
		tc:RegisterEffect(e1)
		if atk>0 then
			-- 这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力数值。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_SET_AVAILABLE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(atk)
			tc:RegisterEffect(e2)
		end
		-- 赋予被装备怪兽自定义标记效果（代码66094973），用于标识自身当前已通过本卡效果装备了怪兽
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_EQUIP)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
		e3:SetCode(66094973)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
	end
end
-- 定义②效果的发动条件函数：自身本回合攻击宣言次数大于0
function c66094973.poscon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetAttackedCount()>0
end
-- 定义②效果的处理函数：若自身仍处于攻击表示，则变为表侧守备表示
function c66094973.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsAttackPos() then
		-- 将自身表示形式变更为表侧守备表示
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- 定义③效果的发动条件函数：自身当前带有由①效果装备怪兽产生的标记效果（66094973）
function c66094973.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsHasEffect(66094973)
end
-- 定义③效果的发动检测函数：获取e1记录的装备怪兽tc并设为广义对象，声明特殊召唤操作信息
function c66094973.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=e:GetLabelObject():GetLabelObject()
	-- 将记录的装备怪兽tc设置为当前连锁的处理对象
	Duel.SetTargetCard(tc)
	-- 声明本次连锁将特殊召唤tc的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
end
-- 定义③效果的处理函数：若tc仍与效果相关且可特殊召唤，则在对方场上表侧守备表示特殊召唤，否则送去墓地
function c66094973.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的装备怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查tc仍与当前连锁相关，且控制者tp具备特殊召唤资格
	if tc:IsRelateToEffect(e) and Duel.IsPlayerCanSpecialSummon(tp) then
		-- 尝试将装备怪兽tc在对方场上表侧守备表示特殊召唤，若因格子已满或限制等原因失败则返回0
		if Duel.SpecialSummon(tc,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)==0 then
			-- 特殊召唤失败时的规则兜底处理：将tc以效果原因送去墓地。静态警告(YGO402)属误报/合法惯用法：此为SpecialSummon失败后的兜底送墓，按OCG/ygopro惯例不应额外声明CATEGORY_TOGRAVE
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
	end
end
