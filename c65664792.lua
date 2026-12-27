--華麗なるハーピィ・レディ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：选自己场上1只「鹰身女郎三姐妹」回到持有者卡组。那之后，可以把3只原本卡名不同的「鹰身」怪兽从自己的手卡·卡组·墓地各选1只特殊召唤。这张卡的发动后，直到回合结束时自己不是风属性怪兽不能特殊召唤。
-- ②：场上的这张卡被对方的效果或者自己的「鹰身」卡的效果破坏的场合发动。从卡组把1只「鹰身」怪兽加入手卡。
function c65664792.initial_effect(c)
	-- 在卡片数据中记录本卡效果文本记载了「鹰身女郎三姐妹」（卡号12206212）
	aux.AddCodeList(c,12206212)
	-- 这个卡名的①②的效果1回合各能使用1次。①：选自己场上1只「鹰身女郎三姐妹」回到持有者卡组。那之后，可以把3只原本卡名不同的「鹰身」怪兽从自己的手卡·卡组·墓地各选1只特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,65664792)
	e1:SetTarget(c65664792.target)
	e1:SetOperation(c65664792.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：场上的这张卡被对方的效果或者自己的「鹰身」卡的效果破坏的场合发动。从卡组把1只「鹰身」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	-- [YGO401 真实缺陷] 卡文②为必发效果（「…破坏的场合发动。」且无选发词，官方数据库补充说明明确为「必ず発動する効果」），但脚本错误使用了选发类型 EFFECT_TYPE_TRIGGER_O，导致玩家可选择不发动且影响连锁顺序与必发裁定；应改为 EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F。另经查 ocgcore/effect.cpp:314，EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F 本身即可在伤害步骤发动，无需额外加 EFFECT_FLAG_DAMAGE_STEP。
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,65664793)
	e2:SetCondition(c65664792.thcon)
	e2:SetTarget(c65664792.thtg)
	e2:SetOperation(c65664792.thop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选卡名为「鹰身女郎三姐妹」且可以返回卡组的卡
function c65664792.tdfilter(c)
	return c:IsCode(12206212) and c:IsAbleToDeck()
end
-- 过滤函数：筛选「鹰身」怪兽且可以被当前效果正常特殊召唤的卡
function c65664792.spfilter(c,e,tp)
	return c:IsSetCard(0x64) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 手卡特招候选过滤函数：自身可特招且卡组中存在可配套特招的原本卡名不同的「鹰身」怪兽
function c65664792.spfilter1(c,e,tp)
	return c65664792.spfilter(c,e,tp)
		-- 检查卡组中是否存在至少1只满足 spfilter2 条件（原本卡名不同且墓地也有第三只可配套特招）的卡
		and Duel.IsExistingMatchingCard(c65664792.spfilter2,tp,LOCATION_DECK,0,1,nil,e,tp,c)
end
-- 卡组特招候选过滤函数：自身可特招、与手卡所选怪兽原本卡名不同且墓地存在第三只可配套特招的「鹰身」怪兽
function c65664792.spfilter2(c,e,tp,c1)
	return c65664792.spfilter(c,e,tp)
		and not c:IsOriginalCodeRule(c1:GetOriginalCodeRule())
		-- 检查墓地中是否存在至少1只满足 spfilter3 条件（与前两只原本卡名均不同）的卡
		and Duel.IsExistingMatchingCard(c65664792.spfilter3,tp,LOCATION_GRAVE,0,1,nil,e,tp,c1,c)
end
-- 墓地特招候选过滤函数：自身可特招且与手卡、卡组所选怪兽的原本卡名均不相同
function c65664792.spfilter3(c,e,tp,c1,c2)
	return c65664792.spfilter(c,e,tp)
		and not c:IsOriginalCodeRule(c1:GetOriginalCodeRule())
		and not c:IsOriginalCodeRule(c2:GetOriginalCodeRule())
end
-- 效果①的发动检查与操作信息设置：检查自己场上是否存在可回卡组的「鹰身女郎三姐妹」并登记回卡组操作信息
function c65664792.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上（LOCATION_ONFIELD）是否存在满足 tdfilter 条件的「鹰身女郎三姐妹」
	if chk==0 then return Duel.IsExistingMatchingCard(c65664792.tdfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 登记当前连锁将要把1张卡返回卡组的操作信息（小瑕疵：此处来源区域写了 LOCATION_MZONE，与 tdfilter 扫描的 LOCATION_ONFIELD 略有不一致）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_MZONE)
end
-- 效果①的处理函数：先选1只「鹰身女郎三姐妹」回卡组，再按条件可选地从手卡·卡组·墓地各选1只原本卡名不同的「鹰身」怪兽同时特招
function c65664792.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己场上选择1只可返回卡组的「鹰身女郎三姐妹」（不取对象）
	local dg=Duel.SelectMatchingCard(tp,c65664792.tdfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 若成功选中并把「鹰身女郎三姐妹」洗回持有者卡组则继续判定后续可选特招
	if #dg>0 and Duel.SendtoDeck(dg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=3 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查手卡中是否存在至少1只满足联动特招条件（可与卡组·墓地凑齐3只原本卡名不同的「鹰身」怪兽）的怪兽
		and Duel.IsExistingMatchingCard(c65664792.spfilter1,tp,LOCATION_HAND,0,1,nil,e,tp)
		-- 询问玩家是否执行后续的特殊召唤处理
		and Duel.SelectYesNo(tp,aux.Stringid(65664792,2)) then  --"是否特殊召唤？"
		-- 向自己发送提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡选择1只满足联动条件的「鹰身」怪兽
		local sg1=Duel.SelectMatchingCard(tp,c65664792.spfilter1,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		-- 向自己发送提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只与手卡所选原本卡名不同且墓地有配套卡的「鹰身」怪兽
		local sg2=Duel.SelectMatchingCard(tp,c65664792.spfilter2,tp,LOCATION_DECK,0,1,1,nil,e,tp,sg1:GetFirst())
		-- 向自己发送提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只与手卡、卡组所选原本卡名均不同的「鹰身」怪兽
		local sg3=Duel.SelectMatchingCard(tp,c65664792.spfilter3,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,sg1:GetFirst(),sg2:GetFirst())
		sg1:Merge(sg2)
		sg1:Merge(sg3)
		-- 中断当前效果，使回卡组与后续特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将合并后的3只「鹰身」怪兽同时表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg1,0,tp,tp,false,false,POS_FACEUP)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是风属性怪兽不能特殊召唤。②：场上的这张卡被对方的效果或者自己的「鹰身」卡的效果破坏的场合发动。从卡组把1只「鹰身」怪兽加入手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetTarget(c65664792.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 在卡片发动时为自己注册直到回合结束时不能特殊召唤非风属性怪兽的誓约限制
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特殊召唤限制判定函数：禁止特殊召唤非风属性的怪兽
function c65664792.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_WIND)
end
-- 效果②的发动条件函数：检查破坏前在自己场上且由对方或自己「鹰身」卡造成（隐患：未检查 bit.band(r,REASON_EFFECT)~=0 及 re~=nil，若遭规则等非效果破坏可能误触发，且 rp==tp 时 re 为 nil 会报错）
function c65664792.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and (rp==1-tp or (rp==tp and re:GetHandler():IsSetCard(0x64))) and c:IsPreviousControler(tp)
end
-- 过滤函数：筛选卡组中可以加入手卡的「鹰身」怪兽
function c65664792.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x64) and c:IsAbleToHand()
end
-- 效果②的发动检查与操作信息设置：必发效果（chk==0 恒返回 true）并登记从卡组加入手卡的操作信息
function c65664792.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁将要从卡组把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果②的处理函数：从卡组选择1只「鹰身」怪兽加入手卡并向对方展示
function c65664792.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只可加入手卡的「鹰身」怪兽
	local g=Duel.SelectMatchingCard(tp,c65664792.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的「鹰身」怪兽加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
