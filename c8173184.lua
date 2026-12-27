--リペア・ジェネクス・コントローラー
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 4星以下的「次世代」怪兽1只
-- 自己对「修复次世代控制员」1回合只能有1次特殊召唤。
-- ①：这张卡连接召唤的场合才能发动。从自己墓地把1只「次世代」怪兽加入手卡。
-- ②：「次世代」怪兽用抽卡以外的方法加入自己手卡的场合才能发动（同一连锁上最多1次）。进行1只「次世代」怪兽的召唤。这个回合，自己不用以「次世代」调整为同调素材的同调召唤不能从额外卡组把怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：设置1只4星以下「次世代」怪兽的连接召唤手续、苏生限制、每回合只能特招1次，以及①连接召唤时回收墓地「次世代」怪兽、②「次世代」怪兽抽卡以外加入手卡时追加召唤「次世代」怪兽并施加额外卡组同调限制（注意本卡脚本头部标有 --not fully implemented，部分机制依赖辅助函数尚未完全实装）。
function s.initial_effect(c)
	-- 为这张卡添加连接召唤手续：需要1只满足 s.mfilter 条件的怪兽作为连接素材。
	aux.AddLinkProcedure(c,s.mfilter,1,1)
	c:EnableReviveLimit()
	c:SetSPSummonOnce(id)
	-- ①：这张卡连接召唤的场合才能发动。从自己墓地把1只「次世代」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"墓地加入手卡"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：「次世代」怪兽用抽卡以外的方法加入自己手卡的场合才能发动（同一连锁上最多1次）。进行1只「次世代」怪兽的召唤。这个回合，自己不用以「次世代」调整为同调素材的同调召唤不能从额外卡组把怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"召唤"
	e2:SetCategory(CATEGORY_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.smcon)
	e2:SetTarget(s.smtg)
	e2:SetOperation(s.smop)
	c:RegisterEffect(e2)
end
-- 连接召唤素材过滤函数：检查素材怪兽是否为4星以下的「次世代」怪兽（注：此处 IsSetCard 写法有缺陷，见第39行诊断）。
function s.mfilter(c)
	-- 【真实脚本缺陷·YGO318】连接召唤手续的素材过滤函数使用了通用谓词 c:IsSetCard(0x2)，应改用连接素材专用接口 c:IsLinkSetCard(0x2)；否则当场上存在追加或变更连接素材字段的效果时，将无法正确识别该怪兽是否满足「次世代」连接素材条件。
	return c:IsLevelBelow(4) and c:IsSetCard(0x2)
end
-- ①效果的发动条件：仅在这张卡以连接召唤方式特殊召唤成功时才能发动。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 过滤①效果的墓地回收目标：筛选墓地中可加入手卡的「次世代」卡片（注：此处缺少 c:IsType(TYPE_MONSTER) 判定，见第45行诊断）。
function s.thfilter(c)
	-- 【潜在脚本缺陷·YGO264】卡文①明确限定从自己墓地把1只「次世代」怪兽加入手卡，但墓地（非怪兽区）过滤函数 s.thfilter 仅检查了 c:IsSetCard(0x2) 与 c:IsAbleToHand()，缺少 c:IsType(TYPE_MONSTER)；一旦「次世代」字段存在或后续扩充魔法·陷阱卡，将会误检并错误允许回收魔陷卡，正确写法应补充 c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0x2) and c:IsAbleToHand()
end
-- ①效果的发动合法性检查与操作信息登记：检查自己墓地是否有可加入手卡的「次世代」卡。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1张满足 s.thfilter 条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置当前连锁的操作信息：预计将1张自己墓地的卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ①效果的处理：从自己墓地选择1张满足条件的卡加入手卡并向对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家显示选择提示：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张满足 s.thfilter 条件的卡（注：因 s.thfilter 漏写 TYPE_MONSTER，存在误检非怪兽字段卡的风险）。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡片以效果加入其持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡片展示给对方确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤②效果可通常召唤的目标：手卡中能够忽略通常召唤次数限制进行召唤的「次世代」怪兽。
function s.smfilter(c)
	return c:IsSetCard(0x2) and c:IsSummonable(true,nil)
end
-- 过滤②效果的触发事件卡：必须是「次世代」怪兽、由自己控制、并非因抽卡加入手卡，且排除未公开的里侧回手及未确认加手的情况。
function s.trigfilter(c,tp)
	return c:IsSetCard(0x2) and c:IsControler(tp) and c:IsType(TYPE_MONSTER) and not c:IsReason(REASON_DRAW)
		and not (c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEDOWN) and not c:IsPublic())
		and (not c:IsStatus(STATUS_TO_HAND_WITHOUT_CONFIRM) or (c:IsStatus(STATUS_TO_HAND_WITHOUT_CONFIRM) and c:IsPublic()))
end
-- ②效果的发动条件：检查本次加入手卡的卡片组中是否存在至少1只满足触发条件的「次世代」怪兽。
function s.smcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.trigfilter,1,nil,tp)
end
-- ②效果的发动合法性检查与操作信息登记：检查自己手卡是否存在可直接召唤的「次世代」怪兽。
function s.smtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1只满足 s.smfilter 条件、当前可以进行召唤的「次世代」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.smfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 设置当前连锁的操作信息：预计进行1只怪兽的通常召唤（CATEGORY_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- ②效果的处理：从自己手卡选择1只「次世代」怪兽进行召唤，并登记本回合从额外卡组特招必须是以「次世代」调整为素材的同调召唤的誓约限制。
function s.smop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向玩家显示选择提示：请选择要召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 让玩家从自己手卡选择1只满足条件的「次世代」怪兽用于召唤。
	local g=Duel.SelectMatchingCard(tp,s.smfilter,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 忽略本回合通常召唤次数限制，将选中的「次世代」怪兽进行通常召唤。
		Duel.Summon(tp,g:GetFirst(),true,nil)
	end
	-- 调用辅助函数登记本回合的誓约限制：自己不用以「次世代」调整为同调素材的同调召唤不能从额外卡组把怪兽特殊召唤。
	aux.RegisterSynchroMaterialRequire(c,tp,s.tlmfilter,RESET_PHASE+PHASE_END)
end
-- 定义同调素材限制过滤函数：要求同调素材必须包含「次世代」调整怪兽。
function s.tlmfilter(c)
	return c:IsSetCard(0x2) and c:IsType(TYPE_TUNER)
end
