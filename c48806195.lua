--セリオンズ“エンプレス”アラシア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或者爬虫类族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：丢弃1张手卡，以自己的魔法与陷阱区域1张「兽带斗神」怪兽卡为对象才能发动。那张卡特殊召唤。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
function c48806195.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己墓地1只「兽带斗神」怪兽或者爬虫类族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。【真实缺陷/YGO382】：eqfilter 与 spop1 均缺少 not c:IsForbidden() 校验。当墓地目标卡受「禁止令」等禁止效果影响时，ocgcore 的 field::equip 与 CheckEquipTarget 不检 STATUS_FORBIDDEN，会导致被禁止的场外卡错误地作为装备卡置入场上，违背禁止令裁定（fid=14185/14310）。正确思路：在 eqfilter 中增加 and not c:IsForbidden()。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48806195,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,48806195)
	e1:SetTarget(c48806195.sptg1)
	e1:SetOperation(c48806195.spop1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：丢弃1张手卡，以自己的魔法与陷阱区域1张「兽带斗神」怪兽卡为对象才能发动。那张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48806195,1))  --"魔陷区怪兽卡特殊召唤（兽带斗神“女帝”阿拉西亚星）"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,48806196)
	e2:SetCost(c48806195.spcost2)
	e2:SetTarget(c48806195.sptg2)
	e2:SetOperation(c48806195.spop2)
	c:RegisterEffect(e2)
	-- ③：有这张卡装备的「兽带斗神」怪兽得到这个卡名的②的效果（通过 EFFECT_TYPE_GRANT 授予）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c48806195.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c48806195.atkcon)
	c:RegisterEffect(e4)
end
-- 装备对象过滤器：筛选自己墓地中满足 CheckUniqueOnField 的爬虫类族或「兽带斗神」(0x179)怪兽。【真实缺陷/YGO382】：缺少 not c:IsForbidden() 校验，被「禁止令」等禁止的卡仍可能被选作对象并经 Duel.Equip 置入场上，违背裁定 fid=14185/14310。应补充 and not c:IsForbidden()。
function c48806195.eqfilter(c,tp)
	return (c:IsRace(RACE_REPTILE) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- 效果①的目标函数：检查怪兽区与魔陷区空格、墓地装备对象及自身能否特殊召唤
function c48806195.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c48806195.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 检查自己怪兽区和魔法与陷阱区域是否都至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只符合 eqfilter 条件的怪兽作为效果对象
		and Duel.IsExistingTarget(c48806195.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向操作玩家发出选择要装备的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己墓地选择1只符合条件的怪兽作为效果对象
	local sg=Duel.SelectTarget(tp,c48806195.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置操作信息：将对象怪兽从墓地移出
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 设置操作信息：将手卡的自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：将自身从手卡特殊召唤成功后，将墓地对象怪兽当作装备卡装备给自身并赋予装备限制。【真实缺陷/YGO382】：执行 Duel.Equip 前未检查 not tc:IsForbidden()，若对象卡处于禁止状态会被错误置入魔陷区。
function c48806195.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己怪兽区仍有空格且自身仍与效果关联
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将自身从手卡表侧表示特殊召唤到自己场上，并确认特殊召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取发动时指定的墓地怪兽对象
		local tc=Duel.GetFirstTarget()
		-- 检查对象怪兽仍与效果关联且自己魔陷区仍有可用空格
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 将墓地的对象怪兽作为自己的装备卡装备给自身（保持原有表示形式）。【真实缺陷/YGO382】：场外卡经 Duel.Equip 作为装备卡置入场上但 eqfilter 与此处均缺少 not c:IsForbidden() 校验（ocgcore field::equip 与 CheckEquipTarget 均不检 STATUS_FORBIDDEN）。实际影响：受「禁止令」等效果影响的卡会被非法置入场上装备，违背裁定 fid=14185/14310。正确思路：在 eqfilter（及必要的处理复检）中增加 not c:IsForbidden()。
			Duel.Equip(tp,tc,c,false)
			-- 为作为装备卡装备的怪兽赋予装备限制效果：只能装备给这张卡本身（e:GetOwner()）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c48806195.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 装备限制判定函数：限定装备对象必须是赋予该限制的怪兽本身
function c48806195.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 效果②的发动代价函数：检查并从手卡丢弃1张可丢弃的卡
function c48806195.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可以丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选择1张卡作为代价丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 效果②的特殊召唤过滤器：筛选表侧表示且可特殊召唤的「兽带斗神」(0x179)怪兽
function c48806195.spfilter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x179) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：检查怪兽区空格及自己魔陷区是否存在可特殊召唤的「兽带斗神」怪兽卡
function c48806195.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c48806195.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否有可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔法与陷阱区域是否存在至少1张满足 spfilter 条件的卡作为对象
		and Duel.IsExistingTarget(c48806195.spfilter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向对方提示自己选择发动了效果②的描述信息
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向操作玩家发出选择要特殊召唤的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己魔陷区选择1张符合条件的「兽带斗神」怪兽卡作为对象
	local g=Duel.SelectTarget(tp,c48806195.spfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 设置操作信息：将对象怪兽卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果②的处理函数：若对象卡仍与效果关联则将其特殊召唤
function c48806195.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的魔陷区对象怪兽卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 授予效果②的对象过滤器：筛选装备有这张卡的「兽带斗神」(0x179)怪兽
function c48806195.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- 攻击力上升效果的条件函数：确认装备着这张卡的怪兽存在且属于「兽带斗神」(0x179)
function c48806195.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
