--ペンギン勇士
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次，把这张卡作为同调素材的场合，不是水属性怪兽的同调召唤不能使用。
-- ①：自己场上有怪兽被盖放的场合才能发动。这张卡从手卡特殊召唤。那之后，可以让这张卡的等级下降1星或者2星。
-- ②：以自己场上1只里侧守备表示怪兽为对象才能发动。那只怪兽变成表侧守备表示。这个效果把「企鹅」怪兽以外的怪兽变成表侧守备表示的场合，那个效果无效化。
function c14761450.initial_effect(c)
	-- 把这张卡作为同调素材的场合，不是水属性怪兽的同调召唤不能使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetValue(c14761450.synlimit)
	c:RegisterEffect(e1)
	-- ①：自己场上有怪兽被盖放的场合才能发动。这张卡从手卡特殊召唤。那之后，可以让这张卡的等级下降1星或者2星。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(14761450,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_MSET)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,14761450)
	e2:SetCondition(c14761450.spcon1)
	e2:SetTarget(c14761450.sptg)
	e2:SetOperation(c14761450.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_CHANGE_POS)
	e3:SetCondition(c14761450.spcon2)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetCondition(c14761450.spcon2)
	c:RegisterEffect(e4)
	-- ②：以自己场上1只里侧守备表示怪兽为对象才能发动。那只怪兽变成表侧守备表示。这个效果把「企鹅」怪兽以外的怪兽变成表侧守备表示的场合，那个效果无效化。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(14761450,1))
	e5:SetCategory(CATEGORY_POSITION)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetCountLimit(1,14761451)
	e5:SetTarget(c14761450.postg)
	e5:SetOperation(c14761450.posop)
	c:RegisterEffect(e5)
end
-- 同调素材限制回调：若目标同调怪兽存在且不是水属性则返回 true（禁止作为素材）
function c14761450.synlimit(e,c)
	if not c then return false end
	return not c:IsAttribute(ATTRIBUTE_WATER)
end
-- e2（EVENT_MSET）发动条件：被盖放的怪兽中存在自己控制的怪兽
function c14761450.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsControler,1,nil,tp)
end
-- 过滤条件：处于里侧表示且控制者为自己
function c14761450.cfilter(c,tp)
	return c:IsFacedown() and c:IsControler(tp)
end
-- e3/e4（表示形式变更/特召成功）发动条件：事件卡组中存在自己控制的里侧怪兽
function c14761450.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c14761450.cfilter,1,nil,tp)
end
-- e2/e3/e4 的发动校验：检查自己主要怪兽区有空位且这张卡可以从手卡正常特殊召唤
function c14761450.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己场上是否有可用的主要怪兽区空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 声明当前连锁将执行特殊召唤这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：将手卡的这张卡特殊召唤，成功且等级在 2 星以上时可选择下降 1 星、下降 2 星或不改变等级
function c14761450.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断这张卡是否仍与效果关联、是否成功特殊召唤且当前等级在 2 星以上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and c:IsLevelAbove(2) then
		local off=1
		local ops,opval={},{}
		ops[off]=aux.Stringid(14761450,2)  --"等级下降1星"
		opval[off]=-1
		off=off+1
		if c:IsLevelAbove(3) then
			ops[off]=aux.Stringid(14761450,3)  --"等级下降2星"
			opval[off]=-2
			off=off+1
		end
		ops[off]=aux.Stringid(14761450,4)  --"什么都不做"
		opval[off]=0
		-- 让玩家从可选的降星选项（及“什么都不做”）中选择一项，索引转为从 1 开始
		local op=Duel.SelectOption(tp,table.unpack(ops))+1
		local sel=opval[op]
		if sel==0 then return end
		-- 中断效果处理，使之后的等级变化与特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 那之后，可以让这张卡的等级下降1星或者2星。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetValue(sel)
		c:RegisterEffect(e1)
	end
end
-- ②效果对象过滤条件：里侧守备表示且可以改变表示形式的怪兽
function c14761450.filter(c)
	return c:IsPosition(POS_FACEDOWN_DEFENSE) and c:IsCanChangePosition()
end
-- e5 的发动目标：校验并选取自己场上 1 只里侧守备表示怪兽作为对象，声明改变表示形式操作信息
function c14761450.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c14761450.filter(chkc) end
	-- 发动时检查自己场上是否存在符合条件的里侧守备表示怪兽
	if chk==0 then return Duel.IsExistingTarget(c14761450.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示自己选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 选取自己场上 1 只符合条件的里侧守备表示怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c14761450.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 声明当前连锁将改变目标怪兽的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- e5 的效果处理：将对象怪兽变为表侧守备表示；若变为了表侧守备且不是「企鹅」怪兽，则赋予其效果无效化
function c14761450.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsPosition(POS_FACEUP_DEFENSE) then
		-- 将对象怪兽 tc 改为表侧守备表示
		Duel.ChangePosition(tc,POS_FACEUP_DEFENSE)
		if tc:IsPosition(POS_FACEUP_DEFENSE) and not tc:IsSetCard(0x5a) then
			local c=e:GetHandler()
			-- 这个效果把「企鹅」怪兽以外的怪兽变成表侧守备表示的场合，那个效果无效化（赋予 EFFECT_DISABLE）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1,true)
			-- 这个效果把「企鹅」怪兽以外的怪兽变成表侧守备表示的场合，那个效果无效化（赋予 EFFECT_DISABLE_EFFECT；缺陷见 id 27）。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 真实缺陷 [YGO307]：e2（EFFECT_DISABLE_EFFECT）缺少 e2:SetValue(RESET_TURN_SET)。根据 ocgcore processor.cpp 实现，创建 EFFECT_DISABLE_CHAIN 时 reset_flag 会按 RESET_EVENT | deffect->get_value() 计算；缺少 SetValue(RESET_TURN_SET) 时 value 为 0，怪兽发动效果后若变为里侧表示，主动发动路径下挂上的无效标记可能无法正确重置。应在 e2 上补写 e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2,true)
		end
	end
end
