--天昇星テンマ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：在只有对方场上才有怪兽存在的场合或者在自己场上有地属性怪兽存在的场合，这张卡可以不用解放作召唤。
-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从手卡把1只战士族·地属性·5星怪兽特殊召唤。
-- ③：1回合1次，自己场上的战士族怪兽为对象的对方的效果发动时才能发动。这张卡的攻击力下降500，那个发动无效并破坏。
function c33837653.initial_effect(c)
	-- ①：在只有对方场上才有怪兽存在的场合或者在自己场上有地属性怪兽存在的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33837653,0))  --"不用解放作召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c33837653.ntcon)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从手卡把1只战士族·地属性·5星怪兽特殊召唤。（e2处理通常召唤成功，e3克隆处理特殊召唤成功，共享卡名1回合1次限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33837653,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,33837653)
	e2:SetTarget(c33837653.sptg)
	e2:SetOperation(c33837653.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：1回合1次，自己场上的战士族怪兽为对象的对方的效果发动时才能发动。这张卡的攻击力下降500，那个发动无效并破坏。【脚本缺陷 YGO402】e4的SetCategory仅写了CATEGORY_NEGATE，遗漏了CATEGORY_DESTROY，尽管distg设置了CATEGORY_DESTROY操作信息且disop调用了Duel.Destroy；会影响依赖HasCategory(CATEGORY_DESTROY)的检测（如防破坏/AI分类查询），应改为CATEGORY_NEGATE+CATEGORY_DESTROY。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(33837653,2))
	e4:SetCategory(CATEGORY_NEGATE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c33837653.discon)
	e4:SetTarget(c33837653.distg)
	e4:SetOperation(c33837653.disop)
	c:RegisterEffect(e4)
end
-- 过滤函数cfilter：判断卡片是否为表侧表示的地属性怪兽。
function c33837653.cfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_EARTH)
end
-- ①效果的召唤条件检查函数ntcon：在无须解放(minc==0)、自身等级5以上且自己怪兽区有空位时，检查是否满足免解放召唤条件。
function c33837653.ntcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查免解放数量要求(minc==0)、自身等级在5星以上，且自己怪兽区至少有1个空位。
	return minc==0 and c:IsLevelAbove(5) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 条件分支一：对方场上有怪兽且自己场上没有怪兽。
		and ((Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0)
		-- 条件分支二：自己怪兽区存在表侧表示的地属性怪兽。
		or Duel.IsExistingMatchingCard(c33837653.cfilter,tp,LOCATION_MZONE,0,1,nil))
end
-- 过滤函数filter1：判断卡片是否为可被本效果正规特殊召唤的战士族·5星·地属性怪兽。
function c33837653.filter1(c,e,tp)
	return c:IsRace(RACE_WARRIOR) and c:IsLevel(5) and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查函数sptg：检查自己怪兽区是否有空位且手卡中是否存在满足filter1条件的怪兽，并设置特殊召唤操作信息。
function c33837653.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己主要怪兽区有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认自己手卡存在可特殊召唤的战士族·5星·地属性怪兽。
		and Duel.IsExistingMatchingCard(c33837653.filter1,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的处理函数spop：确认空位后，让玩家从手卡选择1只战士族·5星·地属性怪兽表侧表示特殊召唤。
function c33837653.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区仍有空位，否则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在手卡中选择1只符合filter1条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c33837653.filter1,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数filter2：判断卡片是否为自己场上表侧表示的战士族怪兽。
function c33837653.filter2(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_WARRIOR)
end
-- ③效果的发动条件discon：自身未被战斗破坏，对方发动了取对象效果且对象包含自己场上的战士族怪兽，并且该连锁发动可被无效。
function c33837653.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取该连锁发动时指定的全部对象卡片组。
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 确认是对方发动的效果(rp==1-tp)、存在对象卡且其中至少有1只自己场上表侧表示的战士族怪兽，并且该发动可以被无效。
	return rp==1-tp and g and g:IsExists(c33837653.filter2,1,nil,tp) and Duel.IsChainNegatable(ev)
end
-- ③效果的目标函数distg：检查自身攻击力是否在500以上，并登记发动无效及（若对象卡仍在且可破坏）破坏的操作信息。
function c33837653.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAttackAbove(500) end
	-- 登记操作信息：使当前对方发动的连锁效果无效。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 登记操作信息：破坏对方发动效果的那张卡。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ③效果的处理函数disop：若自身仍表侧在场且攻击力500以上，则下降500攻击力，成功下降后无效该发动并破坏其卡。
function c33837653.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:IsAttackAbove(500) then
		-- 这张卡的攻击力下降500
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 若成功无效该连锁发动，且发动该效果的卡仍与该效果保持关联。
			if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
				-- 破坏对方发动效果的卡片。【脚本缺陷 YGO402】此处调用了Duel.Destroy(eg,REASON_EFFECT)，但效果e4注册时SetCategory只设置了CATEGORY_NEGATE，遗漏了CATEGORY_DESTROY；这会导致依赖分类检测的效果或AI无法识别该效果包含破坏处理，应在e4注册时补全为e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)。
				Duel.Destroy(eg,REASON_EFFECT)
			end
		end
	end
end
