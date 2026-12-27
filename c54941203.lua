--調律の魔術師
-- 效果：
-- 「调律之魔术师」的①的效果1回合只能使用1次。
-- ①：这张卡在手卡·墓地存在，自己的灵摆区域有2张「魔术师」卡存在的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
-- ②：这张卡召唤·特殊召唤成功的场合发动。对方回复400基本分，那之后自己受到400伤害。
function c54941203.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在，自己的灵摆区域有2张「魔术师」卡存在的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。（「调律之魔术师」的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(54941203,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCountLimit(1,54941203)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCondition(c54941203.spcon)
	e1:SetTarget(c54941203.sptg)
	e1:SetOperation(c54941203.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合发动。对方回复400基本分，那之后自己受到400伤害。【真实缺陷(YGO402)】e2:SetCategory仅设置了CATEGORY_RECOVER，漏写了CATEGORY_DAMAGE（且e3克隆自e2同样缺失），尽管rectg已登记CATEGORY_DAMAGE的OperationInfo。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTarget(c54941203.rectg)
	e2:SetOperation(c54941203.recop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 效果①的发动条件函数：检查自己的灵摆区域是否存在2张「魔术师」（0x98）字段的卡。
function c54941203.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区（LOCATION_PZONE）是否有至少2张卡名含「魔术师」（0x98）的卡。
	return Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_PZONE,0,2,nil,0x98)
end
-- 效果①的发动合法性校验函数：检查自己怪兽区有空位且此卡可特殊召唤。
function c54941203.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己怪兽区是否还有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：预计特殊召唤此卡自身1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：若自身仍与效果关联则特殊召唤到自己场上，成功后赋予离场时除外的效果。
function c54941203.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 尝试将此卡以表侧表示特殊召唤到自己场上，并判断是否成功。
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。（后接e2相关子函数rectg与recop，对应②效果：对方回复400基本分，那之后自己受到400伤害）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
-- 效果②的Target函数：必发效果始终可发动，设定对象玩家为对方并登记回复400和伤害400的操作信息。
function c54941203.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将本次连锁的对象玩家设为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 登记操作信息：预计使对方（1-tp）回复400基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,1-tp,400)
	-- 登记操作信息：预计使自己（tp）受到400效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,400)
end
-- 效果②的处理函数：获取对象玩家使其回复400基本分，若实际回复成功则中断处理并给自己400效果伤害。
function c54941203.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家（p）。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 使玩家p（对方）回复400基本分，并判断是否实际回复成功（返回值不为0）。
	if Duel.Recover(p,400,REASON_EFFECT)~=0 then
		-- 中断当前效果处理，使后续自己受到伤害视为与对方回复不同时处理（遵循卡文“那之后”）。
		Duel.BreakEffect()
		-- 使自己（tp）受到400效果伤害。【真实缺陷(YGO402)】e2:SetCategory仅设置了CATEGORY_RECOVER，漏写了CATEGORY_DAMAGE（e3克隆自e2同样缺失），尽管rectg已登记CATEGORY_DAMAGE的SetOperationInfo；会导致依赖Effect.IsHasCategory(CATEGORY_DAMAGE)的效果或检测漏判。应将e2的SetCategory改为CATEGORY_RECOVER+CATEGORY_DAMAGE。
		Duel.Damage(tp,400,REASON_EFFECT)
	end
end
