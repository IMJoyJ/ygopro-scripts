--スプリガンズ・メリーメイカー
-- 效果：
-- 4星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡从额外卡组特殊召唤的场合才能发动。从卡组把1只「护宝炮妖」怪兽送去墓地。
-- ②：对方的主要阶段以及战斗阶段才能发动。这张卡直到结束阶段除外。把持有超量素材2个以上的这张卡除外的场合，可以再从额外卡组把以「阿不思的落胤」为融合素材的1只融合怪兽送去墓地。
local s,id,o=GetID()
-- 注册卡号68468459的关联卡名、4星怪兽×2的超量召唤手续及苏生限制，并注册①②两个效果（【真实缺陷】e1与e2的SetCountLimit误共用同一计数ID 48285768，违反卡文「①②的效果1回合各能使用1次」；另e2漏写CATEGORY_TOGRAVE）
function c48285768.initial_effect(c)
	-- 记录这张卡的卡文记载了「阿不思的落胤」（卡号68468459）
	aux.AddCodeList(c,68468459)
	-- 设置超量召唤手续：4星怪兽×2
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- ①：这张卡从额外卡组特殊召唤的场合才能发动。从卡组把1只「护宝炮妖」怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48285768,0))  --"从卡组把1只「护宝炮妖」怪兽送去墓地"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,48285768)
	e1:SetCondition(c48285768.tgcon)
	e1:SetTarget(c48285768.tgtg)
	e1:SetOperation(c48285768.tgop)
	c:RegisterEffect(e1)
	-- ②：对方的主要阶段以及战斗阶段才能发动。这张卡直到结束阶段除外。把持有超量素材2个以上的这张卡除外的场合，可以再从额外卡组把以「阿不思的落胤」为融合素材的1只融合怪兽送去墓地。（【真实缺陷】本效果与e1误共用计数ID 48285768，且SetCategory仅声明CATEGORY_REMOVE而漏声明CATEGORY_TOGRAVE）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48285768,1))  --"这张卡直到结束阶段除外"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END)
	-- 【真实缺陷 / YGO263】卡文明文「这个卡名的①②的效果1回合各能使用1次」，但本行e2:SetCountLimit(1,48285768)与e1（第18行）误共用了同一计数ID 48285768。实际影响：本回合发动①效果后将无法发动②效果（反之亦然）。正确思路：应将e2改为e2:SetCountLimit(1,id+o)（即48285768+1），与e1区分独立计数。
	e2:SetCountLimit(1,48285768)
	e2:SetCondition(c48285768.rmcon)
	e2:SetTarget(c48285768.rmtg)
	e2:SetOperation(c48285768.rmop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：检查这张卡是否从额外卡组特殊召唤
function c48285768.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end
-- 过滤条件：卡组中可送去墓地的「护宝炮妖」怪兽
function c48285768.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x155) and c:IsAbleToGrave()
end
-- ①效果目标检查与操作信息设置：确认卡组存在可送去墓地的「护宝炮妖」怪兽，并登记送墓信息
function c48285768.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方卡组是否存在至少1只满足tgfilter条件的「护宝炮妖」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c48285768.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记本次连锁的操作信息：从己方卡组将1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：让玩家从卡组选择1只「护宝炮妖」怪兽送去墓地
function c48285768.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从己方卡组选择1只满足tgfilter条件的「护宝炮妖」怪兽
	local g=Duel.SelectMatchingCard(tp,c48285768.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果发动条件：检查当前是否为对方回合的主要阶段或战斗阶段
function c48285768.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗阶段
	local ph=Duel.GetCurrentPhase()
	-- 判定当前不是己方回合，且处于主要阶段1、战斗阶段内或主要阶段2
	return Duel.GetTurnPlayer()~=tp and (ph==PHASE_MAIN1 or (ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE) or ph==PHASE_MAIN2)
end
-- ②效果目标检查与操作信息设置：确认这张卡可以被除外，并登记除外信息（【真实遗漏】此处未为可能执行的额外卡组融合怪兽送墓设置CATEGORY_TOGRAVE的SetOperationInfo）
function c48285768.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() end
	-- 登记本次连锁的操作信息：将这张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
-- 过滤条件：额外卡组中以「阿不思的落胤」（68468459）为融合素材的融合怪兽
function c48285768.exfilter(c)
	-- 判定该卡是融合怪兽，且融合素材列表中包含卡号68468459
	return c:IsType(TYPE_FUSION) and aux.IsMaterialListCode(c,68468459)
end
-- ②效果处理：记录超量素材数量并将表侧表示的这张卡暂时除外直到结束阶段；若除外前持有2个以上素材，则可选再从额外卡组将1只指定融合怪兽送去墓地
function c48285768.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		local ct=c:GetOverlayCount()
		-- 将这张卡暂时除外（REASON_TEMPORARY），若成功且原本卡号仍为id则继续注册结束阶段返场效果
		if Duel.Remove(c,0,REASON_EFFECT+REASON_TEMPORARY)~=0 and c:GetOriginalCode()==id then
			-- 这张卡直到结束阶段除外。把持有超量素材2个以上的这张卡除外的场合，可以再从额外卡组把以「阿不思的落胤」为融合素材的1只融合怪兽送去墓地。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetReset(RESET_PHASE+PHASE_END)
			e1:SetLabelObject(c)
			e1:SetCountLimit(1)
			e1:SetOperation(c48285768.retop)
			-- 为己方注册结束阶段将这张卡返回场上的连续效果
			Duel.RegisterEffect(e1,tp)
		end
		-- 检查除外前超量素材数是否至少为2，且额外卡组存在满足exfilter条件的融合怪兽
		if ct>=2 and Duel.IsExistingMatchingCard(c48285768.exfilter,tp,LOCATION_EXTRA,0,1,nil)
			-- 询问玩家是否要再从额外卡组把1只以「阿不思的落胤」为融合素材的融合怪兽送去墓地
			and Duel.SelectYesNo(tp,aux.Stringid(48285768,2)) then  --"是否再把融合怪兽送去墓地？"
			-- 中断效果处理，使后续从额外卡组送去墓地的处理与除外不同时进行
			Duel.BreakEffect()
			-- 提示玩家选择要送去墓地的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			-- 让玩家从额外卡组选择1只满足exfilter条件的融合怪兽
			local g=Duel.SelectMatchingCard(tp,c48285768.exfilter,tp,LOCATION_EXTRA,0,1,1,nil)
			if g:GetCount()>0 then
				-- 【真实遗漏 / YGO402】将选中的融合怪兽以效果从额外卡组送去墓地。但e2的SetCategory仅声明了CATEGORY_REMOVE而未包含CATEGORY_TOGRAVE（且rmtg未设置对应的SetOperationInfo）。实际影响：可能影响依赖CATEGORY_TOGRAVE分类检测的效果交互（虽因从额外卡组送墓不影响灰流丽）。正确思路：e2应补充CATEGORY_TOGRAVE（并在rmtg按需标注操作信息）。
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		end
	end
end
-- 结束阶段返场处理函数：将被暂时除外的这张卡返回场上
function c48285768.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 把LabelObject记录的这张卡返回到场上
	Duel.ReturnToField(e:GetLabelObject())
end
