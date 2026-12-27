--紅玉の宝札
-- 效果：
-- 「红玉之宝札」在1回合只能发动1张。
-- ①：从手卡把1只7星「真红眼」怪兽送去墓地才能发动。自己从卡组抽2张。那之后，可以从卡组把1只7星「真红眼」怪兽送去墓地。
function c32566831.initial_effect(c)
	-- 「红玉之宝札」在1回合只能发动1张。①：从手卡把1只7星「真红眼」怪兽送去墓地才能发动。自己从卡组抽2张。那之后，可以从卡组把1只7星「真红眼」怪兽送去墓地。（脚本缺陷/YGO402：e1:SetCategory仅设置了CATEGORY_DRAW，遗漏了后段可选堆墓所需的CATEGORY_TOGRAVE）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCountLimit(1,32566831+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c32566831.cost)
	e1:SetTarget(c32566831.target)
	e1:SetOperation(c32566831.activate)
	c:RegisterEffect(e1)
end
-- 筛选手卡中可作为代价送去墓地的7星「真红眼」怪兽（0x3b为「真红眼」字段）
function c32566831.cfilter(c)
	return c:IsSetCard(0x3b) and c:IsLevel(7) and c:IsAbleToGraveAsCost()
end
-- 效果发动代价处理函数：检查并从手卡把1只7星「真红眼」怪兽送去墓地
function c32566831.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1只满足条件的7星「真红眼」怪兽可作为代价送去墓地
	if chk==0 then return Duel.IsExistingMatchingCard(c32566831.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 从自己手卡选择1只7星「真红眼」怪兽作为发动代价（REASON_COST）送去墓地
	Duel.DiscardHand(tp,c32566831.cfilter,1,1,REASON_COST,nil)
end
-- 效果发动检测与目标/操作信息设置函数：检查自己能否抽2张卡，并设置抽卡对象玩家与参数
function c32566831.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以通过效果抽2张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将当前连锁的对象玩家设置为发动者tp（因效果设置了EFFECT_FLAG_PLAYER_TARGET）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为2（表示抽卡数量）
	Duel.SetTargetParam(2)
	-- 设置操作信息：预计自己抽2张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 筛选卡组中可被效果送去墓地的7星「真红眼」怪兽
function c32566831.tgfilter(c)
	return c:IsSetCard(0x3b) and c:IsLevel(7) and c:IsAbleToGrave()
end
-- 效果处理函数：先让对象玩家抽2张卡；若抽卡成功且卡组有7星「真红眼」怪兽，则可任意选择再把其中1只送去墓地
function c32566831.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与对象参数d（抽卡数量）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果（REASON_EFFECT）从卡组抽d张（2张）卡，并记录实际抽卡数量dr
	local dr=Duel.Draw(p,d,REASON_EFFECT)
	-- 获取玩家p卡组中所有可被效果送去墓地的7星「真红眼」怪兽组成卡片组g
	local g=Duel.GetMatchingGroup(c32566831.tgfilter,p,LOCATION_DECK,0,nil)
	-- 若实际抽到了卡（dr~=0）且卡组仍有符合条件的怪兽，则询问玩家p是否从卡组把1只7星「真红眼」怪兽送去墓地
	if dr~=0 and g:GetCount()>0 and Duel.SelectYesNo(p,aux.Stringid(32566831,0)) then  --"是否从卡组把1只7星「真红眼」怪兽送去墓地？"
		-- 中断效果处理，使之后的堆墓与之前的抽2张视为不同时处理（与官方FAQ一致）
		Duel.BreakEffect()
		-- 向玩家p弹出提示「请选择要送去墓地的卡」
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local sg=g:Select(p,1,1,nil)
		-- 将玩家p选中的1只7星「真红眼」怪兽以效果送去墓地（脚本缺陷/YGO402：本行调用了Duel.SendtoGrave，但e1:SetCategory仅写了CATEGORY_DRAW未包含CATEGORY_TOGRAVE，会导致依赖IsHasCategory(CATEGORY_TOGRAVE)的效果判定遗漏；应补全为CATEGORY_DRAW+CATEGORY_TOGRAVE）
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
