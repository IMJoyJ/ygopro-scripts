--スキヤナー
-- 效果：
-- 选择从游戏中除外的1只对方怪兽发动。这张卡直到结束阶段时当作和选择怪兽同名卡使用，变成和选择怪兽相同属性·等级·攻击力·守备力。这个效果1回合只能使用1次。这个效果适用的这张卡从场上离开的场合，从游戏中除外。
function c75198893.initial_effect(c)
	-- 选择从游戏中除外的1只对方怪兽发动。这张卡直到结束阶段时当作和选择怪兽同名卡使用，变成和选择怪兽相同属性·等级·攻击力·守备力。这个效果1回合只能使用1次。这个效果适用的这张卡从场上离开的场合，从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75198893,0))  --"卡名变化"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c75198893.target)
	e1:SetOperation(c75198893.operation)
	c:RegisterEffect(e1)
end
-- 定义对象筛选函数：须为表侧表示怪兽、具有等级（IsLevelAbove(0)，从而按官方 FAQ 11259 排除超量/连接怪兽）且未被禁止宣言。
function c75198893.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsLevelAbove(0) and not c:IsForbidden()
end
-- 效果取对象与发动检查函数：检查对方除外区是否存在符合条件的对象怪兽，并取1只为对象。
function c75198893.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(1-tp) and c75198893.filter(chkc) end
	-- 检查对方除外区是否存在至少1只满足条件的表侧表示怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c75198893.filter,tp,0,LOCATION_REMOVED,1,nil) end
	-- 向己方发送选择提示：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让己方选择对方除外区1只满足条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,c75198893.filter,tp,0,LOCATION_REMOVED,1,1,nil)
end
-- 效果处理函数：若自身仍表侧表示且与效果保持联系、对象也仍留在除外区与效果保持联系（符合官方 FAQ 7968），则复制对象原本卡名与原本攻防以及当前属性和等级，并施加离场除外重定向；注意第39行 e1 设了 EFFECT_FLAG_CANNOT_DISABLE 且缺失 RESET_DISABLE，Clone 出的攻防变化 e2/e3 存在缺陷（详见第10条）。
function c75198893.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁取对象所选中的对方除外区怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) then
		local code=tc:GetOriginalCode()
		local ba=tc:GetBaseAttack()
		local bd=tc:GetBaseDefense()
		local at=tc:GetAttribute()
		local lv=tc:GetLevel()
		-- 这张卡直到结束阶段时当作和选择怪兽同名卡使用（同时第41-56行通过 Clone 复制攻击力、守备力、属性与等级）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		-- [真实缺陷/YGO401] 第39行作为 e1~e5 共用模板，不仅给 e1 设置了 EFFECT_FLAG_CANNOT_DISABLE 且未包含 RESET_DISABLE，随后 e2（EFFECT_SET_ATTACK_FINAL）和 e3（EFFECT_SET_DEFENSE_FINAL）通过 e1:Clone() 直接继承了该属性与重置标志。按官方 OCG FAQ 18191 的一般原则，仅作用于自身攻防变化的怪兽效果在受到无限泡影/效果遮蒙者等无效时应失效且临时无效结束后不再恢复；现写法会导致自身复制到的攻防变化无法被无效也不会在无效时重置。建议将攻防变化效果（e2/e3）与改名/属性/等级等效果区分核对并拆开，至少对 e2/e3 移除 EFFECT_FLAG_CANNOT_DISABLE 并补充 +RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_ATTACK_FINAL)
		e2:SetValue(ba)
		c:RegisterEffect(e2)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e3:SetValue(bd)
		c:RegisterEffect(e3)
		local e4=e1:Clone()
		e4:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e4:SetValue(at)
		c:RegisterEffect(e4)
		local e5=e1:Clone()
		e5:SetCode(EFFECT_CHANGE_LEVEL)
		e5:SetValue(lv)
		c:RegisterEffect(e5)
		-- 这个效果适用的这张卡从场上离开的场合，从游戏中除外。
		local e6=Effect.CreateEffect(c)
		e6:SetType(EFFECT_TYPE_SINGLE)
		e6:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e6:SetReset(RESET_EVENT+RESETS_REDIRECT+RESET_PHASE+PHASE_END)
		e6:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e6)
	end
end
