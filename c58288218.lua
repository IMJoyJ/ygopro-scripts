--M・HERO ファーネス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动（这个效果发动的回合，自己不是「英雄」怪兽不能从额外卡组特殊召唤）。从卡组把1张「假面变化」或「融合」加入手卡。那之后，选自己1张手卡丢弃。
-- ②：自己把炎属性以外的「英雄」融合怪兽特殊召唤的场合才能发动。这张卡从手卡·墓地特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
local s,id,o=GetID()
-- 注册卡名记载列表、墓地存在标记、①手卡展示检索并丢弃效果、②特召自身效果以及额外卡组特召限制计数器
function s.initial_effect(c)
	-- 登记此卡效果文本中记载了卡名「假面变化」（21143940）与「融合」（24094653）
	aux.AddCodeList(c,21143940,24094653)
	-- 注册此卡已在墓地存在的检测效果，用于防止②效果在同一连锁/时点内不合规重复触发
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	-- ①：把手卡的这张卡给对方观看才能发动（这个效果发动的回合，自己不是「英雄」怪兽不能从额外卡组特殊召唤）。从卡组把1张「假面变化」或「融合」加入手卡。那之后，选自己1张手卡丢弃。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：自己把炎属性以外的「英雄」融合怪兽特殊召唤的场合才能发动。这张卡从手卡·墓地特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。（缺陷：第77行过滤炎属性以外写法有误）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetLabelObject(e0)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- 添加自定义动作计数器：记录玩家本回合是否从额外卡组特殊召唤过「英雄」以外的怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 计数器过滤函数：非额外卡组特召或表侧「英雄」怪兽不计数，其余额外特召计入违反誓约限制
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsSetCard(0x8) and c:IsFaceup()
end
-- ①效果发动代价检测：需满足此卡未处于公开状态且本回合尚未从额外卡组特召过非「英雄」怪兽
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic()
		-- 检查本回合额外卡组特召计数器为0，确保符合誓约自肃条件
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 注册①效果的誓约自肃（本回合自己不是「英雄」怪兽不能从额外卡组特殊召唤），并包含其后检索丢弃及②效果的相关函数（注意：第77行s.spfilter存在YGO392缺陷，误用not c:IsAttribute(ATTRIBUTE_FIRE)）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将额外卡组只能特召「英雄」怪兽的誓约限制效果注册到控制者tp身上
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制目标函数：禁止从额外卡组特殊召唤不是「英雄」的怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x8) and c:IsLocation(LOCATION_EXTRA)
end
-- 检索过滤函数：筛选卡组中卡号为「假面变化」或「融合」且可加入手卡的卡
function s.thfilter(c)
	return c:IsCode(21143940,24094653) and c:IsAbleToHand()
end
-- ①效果目标函数：检测卡组中是否存在可检索的「假面变化」或「融合」，并登记检索与丢弃操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：确认卡组中存在至少1张符合条件的「假面变化」或「融合」
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记CATEGORY_TOHAND操作信息，预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 登记CATEGORY_HANDES_SELF操作信息，预计丢弃自己1张手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- ①效果处理函数：从卡组将1张「假面变化」或「融合」加入手卡并向对方展示，若成功加入手卡则选自己1张手卡丢弃
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送「请选择要加入手牌的卡」的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张「假面变化」或「融合」
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果方式加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡给对方确认
		Duel.ConfirmCards(1-tp,g)
		if g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
			-- 向自己玩家发送「请选择要丢弃的手牌」的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			-- 从自己手卡中选择1张可被效果丢弃的卡
			local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil,REASON_EFFECT)
			-- 中断当前效果处理，使丢弃手卡与前面的检索视为不同时处理
			Duel.BreakEffect()
			-- 洗切自己手卡以隐藏检索卡的位置信息
			Duel.ShuffleHand(tp)
			-- 将选中的1张手卡以效果丢弃的方式送去墓地
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
-- ②效果触发过滤函数：检查特召成功的怪兽是否为自己场上表侧的炎属性以外「英雄」融合怪兽，且并非由当前已在墓地检测到的同一效果se特召（缺陷：第77行not c:IsAttribute(ATTRIBUTE_FIRE)会漏判多属性怪兽）
function s.spfilter(c,tp,se)
	-- 【真实缺陷/YGO392】卡文要求「炎属性以外」，但此处使用了not c:IsAttribute(ATTRIBUTE_FIRE)；按官方FAQ（fid=23509），同时持有炎属性与其他属性的多属性怪兽也视作「炎属性以外」，当前写法会将其错误排除，应改用c:IsNonAttribute(ATTRIBUTE_FIRE)或c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_FIRE)
	return c:IsSummonPlayer(tp) and not c:IsAttribute(ATTRIBUTE_FIRE) and c:IsSetCard(0x8) and c:IsType(TYPE_FUSION) and c:IsFaceup()
		and (se==nil or c:GetReasonEffect()~=se)
end
-- ②效果发动条件函数：校验事件组eg中是否存在满足s.spfilter的怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetLabelObject():GetLabelObject()
	return eg:IsExists(s.spfilter,1,nil,tp,se)
end
-- ②效果目标函数：确认自己怪兽区有空位且自身可被特殊召唤，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：确认自己怪兽区至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：从手卡·墓地特殊召唤自身，并赋予其离场时除外且不可被无效的重定向效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身仍与连锁相关、不受王家长眠之谷阻碍，并通过SpecialSummonStep从手卡或墓地特殊召唤到自己场上
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
	-- 结束分解特殊召唤流程，正式完成这张卡的特殊召唤
	Duel.SpecialSummonComplete()
end
