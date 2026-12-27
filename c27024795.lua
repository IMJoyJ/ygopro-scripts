--極星霊アルヴィース
-- 效果：
-- 这个卡名的②的效果在决斗中只能使用1次。
-- ①：「极星」连接怪兽的效果只让这张卡被除外的场合才能发动。等级合计直到10的「极星」怪兽从自己场上1只，从卡组2只送去墓地。那之后，从额外卡组把1只「极神」怪兽特殊召唤。
-- ②：自己的「极神」怪兽因战斗以外的方法被对方送去墓地的场合，把墓地的这张卡除外才能发动。同名卡不在自己墓地的1只「极神」怪兽从额外卡组特殊召唤。
function c27024795.initial_effect(c)
	-- ①：「极星」连接怪兽的效果只让这张卡被除外的场合才能发动。等级合计直到10的「极星」怪兽从自己场上1只，从卡组2只送去墓地。那之后，从额外卡组把1只「极神」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(27024795,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_REMOVE)
	e1:SetRange(LOCATION_REMOVED)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(c27024795.spcon)
	e1:SetTarget(c27024795.sptg)
	e1:SetOperation(c27024795.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果在决斗中只能使用1次。②：自己的「极神」怪兽因战斗以外的方法被对方送去墓地的场合，把墓地的这张卡除外才能发动。同名卡不在自己墓地的1只「极神」怪兽从额外卡组特殊召唤。（注意：s.spcon2的rp~=tp存在YGO104真缺陷，详见第70行。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(27024795,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,27024795+EFFECT_COUNT_CODE_DUEL)
	e2:SetCondition(c27024795.spcon2)
	-- 设置②效果的发动代价为aux.bfgcost（将墓地的这张卡自身除外作为Cost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c27024795.sptg2)
	e2:SetOperation(c27024795.spop2)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：校验本次除外事件eg中只有1张卡且正是这张卡自身，并且触发原因效果re是「极星」（0x42）连接怪兽（TYPE_LINK）的效果。
function c27024795.spcon(e,tp,eg,ep,ev,re,r,rp)
	return #eg==1 and eg:GetFirst()==e:GetHandler() and re and re:IsActiveType(TYPE_LINK) and re:GetHandler():IsSetCard(0x42)
end
-- ①效果的送墓素材过滤函数：筛选「极星」（0x42）怪兽，要求在场上为表侧表示或在卡组中，且具有1星以上等级。
function c27024795.matfilter(c)
	return c:IsSetCard(0x42) and c:IsType(TYPE_MONSTER) and (c:IsFaceup() or c:IsLocation(LOCATION_DECK)) and c:IsLevelAbove(1)
end
-- ①效果的组合目标检查函数：校验所选3张卡sg中恰有2张来自卡组（剩余1张必来自场上）、等级合计严格等于10，且将其离场后额外卡组仍存在可特殊召唤的「极神」（0x4b）怪兽。
function c27024795.fgoal(sg,e,tp)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)==2 and sg:GetSum(Card.GetLevel)==10
		-- 在确定sg组合时，预判将sg离场（mg参数）后自己额外卡组中是否仍存在至少1只符合c27024795.spfilter的「极神」怪兽可特殊召唤。
		and Duel.IsExistingMatchingCard(c27024795.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,sg)
end
-- ①效果的额外卡组苏生过滤函数：筛选可常规特殊召唤且考虑送墓卡mg离场后额外怪兽区仍有空位的「极神」（0x4b）怪兽。
function c27024795.spfilter(c,e,tp,mg)
	-- 判定该卡为「极神」（0x4b）字段、可被本效果特殊召唤，且将mg离场后从额外卡组特殊召唤仍有可用区域。
	return c:IsSetCard(0x4b) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mg,c)>0
end
-- ①效果的目标函数：在发动检查时构建卡组与自己怪兽区候选组mg，用CheckSubGroup验证是否存在满足3张组合（场上1+卡组2、等级合计10且有可出「极神」）的方案，并登记送墓3张与额外特召1张的操作信息。
function c27024795.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己卡组与怪兽区内所有满足matfilter的候选「极星」怪兽组mg。
		local mg=Duel.GetMatchingGroup(c27024795.matfilter,tp,LOCATION_DECK+LOCATION_MZONE,0,nil)
		return mg:CheckSubGroup(c27024795.fgoal,3,3,e,tp)
	end
	-- 设置操作信息：预计从自己卡组和怪兽区把3张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,3,tp,LOCATION_DECK+LOCATION_MZONE)
	-- 设置操作信息：预计从自己额外卡组把1只怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：让玩家从卡组与怪兽区选出符合条件的3只「极星」怪兽送去墓地，若成功送墓3只，则再从额外卡组选择1只「极神」怪兽，中断效果（BreakEffect，视作非同时处理）后将其表侧表示特殊召唤。
function c27024795.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时自己卡组与怪兽区内满足matfilter的候选「极星」怪兽组mg。
	local mg=Duel.GetMatchingGroup(c27024795.matfilter,tp,LOCATION_DECK+LOCATION_MZONE,0,nil)
	-- 向玩家tp发送HINTMSG_TOGRAVE提示，指示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=mg:SelectSubGroup(tp,c27024795.fgoal,false,3,3,e,tp)
	-- 若玩家选出sg并以效果原因成功将全部3张卡送去墓地，则进入后续特殊召唤处理。
	if sg and Duel.SendtoGrave(sg,REASON_EFFECT)==3 then
		-- 向玩家tp发送HINTMSG_SPSUMMON提示，指示选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组选择1只当前有空位且可特殊召唤的「极神」怪兽（此时场上素材已离场，故第4参传nil）。
		local tg=Duel.SelectMatchingCard(tp,c27024795.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
		if tg:GetCount()>0 then
			-- 中断当前效果，使前段「送去墓地」与后段「特殊召唤」视为非同时处理（符合官方裁定及「那之后」文本）。
			Duel.BreakEffect()
			-- 将选中的「极神」怪兽以表侧表示从额外卡组特殊召唤到自己场上。
			Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果的事件卡过滤函数：检查被送去墓地的卡在移动前是否属于「极神」（0x4b）且控制者为自己（tp）。（另注：函数未显式排除REASON_BATTLE，常规战斗破坏因e2未带EFFECT_FLAG_DAMAGE_STEP已在伤害步骤内被阻断，但补充not c:IsReason(REASON_BATTLE)会更严谨。）
function c27024795.cfilter(c,tp)
	return c:IsPreviousSetCard(0x4b) and c:IsPreviousControler(tp)
end
-- ②效果的发动条件函数：校验事件卡组中存在满足cfilter的己方「极神」怪兽且送墓玩家rp~=tp（存在YGO104缺陷，详见第70行）。
function c27024795.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO104】判定「被对方送去墓地」使用了rp~=tp而非rp==1-tp！按ocgcore/common.h:401，PLAYER_NONE值为2，当己方「极神」怪兽因规则等原因被送墓且reason_player为PLAYER_NONE（如card.cpp:1661失去对象规则破坏等）时，rp~=tp会错误成立（2~=0/2~=1）导致误触发②；应改为rp==1-tp（并建议在cfilter补充not c:IsReason(REASON_BATTLE)以更严格贴合「战斗以外」卡文）。
	return rp~=tp and eg:IsExists(c27024795.cfilter,1,nil,tp)
end
-- ②效果的特殊召唤过滤函数：筛选「极神」（0x4b）怪兽，要求可常规特殊召唤、额外卡组出怪格子足够，且自己墓地不存在同名卡。
function c27024795.spfilter2(c,e,tp)
	-- 校验该卡为「极神」（0x4b）字段、可被本效果特殊召唤，且自己当前存在可从额外卡组特殊召唤它的可用区域。
	return c:IsSetCard(0x4b) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		-- 检查自己墓地不存在与该「极神」怪兽卡号（同名卡）相同的卡。
		and not Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,c:GetCode())
end
-- ②效果的目标函数：确认额外卡组存在满足spfilter2的「极神」怪兽并登记从额外卡组特殊召唤1只的操作信息。
function c27024795.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验自己额外卡组中是否存在同名卡不在自己墓地且可特殊召唤的「极神」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c27024795.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己额外卡组把1只怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理函数：从自己额外卡组选择1只同名卡不在墓地的「极神」怪兽并以表侧表示特殊召唤。
function c27024795.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送HINTMSG_SPSUMMON提示，指示选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己额外卡组选择1只满足spfilter2的「极神」怪兽。
	local g=Duel.SelectMatchingCard(tp,c27024795.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将选中的「极神」怪兽以表侧表示从额外卡组特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
