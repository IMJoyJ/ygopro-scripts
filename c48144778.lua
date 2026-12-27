--インフェルニティ・コンジュラー
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要自己手卡是0张，对方场上的怪兽的攻击力下降800。
-- ②：这张卡在墓地存在，自己手卡是0张的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c48144778.initial_effect(c)
	-- ①：只要自己手卡是0张，对方场上的怪兽的攻击力下降800。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(-800)
	e1:SetCondition(c48144778.atkcon)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在，自己手卡是0张的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。（缺陷：第41行离场重定向效果缺少 EFFECT_FLAG_CANNOT_DISABLE，见 id 13）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48144778,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,48144778)
	e2:SetCondition(c48144778.spcon)
	e2:SetTarget(c48144778.sptg)
	e2:SetOperation(c48144778.spop)
	c:RegisterEffect(e2)
end
-- 效果①的生效条件函数：检查当前控制者的手卡数量是否为0。
function c48144778.atkcon(e)
	-- 检查该效果控制者的手卡区（LOCATION_HAND）卡片数量是否等于0。
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)==0
end
-- 效果②的发动条件函数：检查发动玩家的手卡数量是否为0。
function c48144778.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家tp的手卡区（LOCATION_HAND）卡片数量是否等于0。
	return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)==0
end
-- 效果②的发动对象/检查函数：确认自己怪兽区有空位且自身可特殊召唤，并登记特殊召唤操作信息。
function c48144778.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认tp的怪兽区存在至少1个空位，且自身满足常规特殊召唤条件（不无视召唤条件和苏生限制）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向当前连锁登记特殊召唤（CATEGORY_SPECIAL_SUMMON）的操作信息，目标为自身1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的效果处理函数：若自身仍与效果关联则从墓地表侧表示特殊召唤自身，并施加离场除外重定向效果（缺陷：重定向效果缺少 EFFECT_FLAG_CANNOT_DISABLE）。
function c48144778.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前效果关联，并尝试以表侧表示特殊召唤到tp的场上；若特殊召唤成功则执行后续重定向。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。（真实脚本缺陷：注册的单卡 EFFECT_LEAVE_FIELD_REDIRECT 效果缺少 EFFECT_FLAG_CANNOT_DISABLE，若该卡离场前被效果无效则无法正确除外，会错误送去墓地。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- [真实缺陷 YGO340] 为特殊召唤后的自身注册单卡离场重定向效果（EFFECT_LEAVE_FIELD_REDIRECT + RESETS_REDIRECT），但未调用 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。正确做法应补充 EFFECT_FLAG_CANNOT_DISABLE，否则该卡在场上被效果无效化（如技能抽取、无限泡影等）后离场时，重定向效果也会被无效，导致卡片错误送去墓地而非除外。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
