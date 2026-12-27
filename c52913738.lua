--破滅の儀式
-- 效果：
-- 「破灭之魔王 加兰道夫」的降临必需。必须从手卡·自己场上把等级合计直到7以上的怪兽解放。可以把自己墓地存在的这张卡从游戏中除外，这个回合自己场上表侧表示存在的仪式怪兽战斗破坏的怪兽不送去墓地回到卡组最上面。
function c52913738.initial_effect(c)
	-- 为这张卡注册仪式召唤效果：「破灭之魔王 加兰道夫」（30646525）的降临必需，必须从手卡·自己场上把等级合计直到7以上的怪兽解放。
	aux.AddRitualProcGreaterCode(c,30646525)
	-- 可以把自己墓地存在的这张卡从游戏中除外，这个回合自己场上表侧表示存在的仪式怪兽战斗破坏的怪兽不送去墓地回到卡组最上面。（注：regcon 仅检查 PHASE_MAIN1，未校验先攻第1回合及无法进入战阶情况，详见第13行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(52913738,0))  --"仪式怪兽战斗破坏的怪兽返回卡组"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCondition(c52913738.regcon)
	-- 设置发动代价为将墓地的这张卡除外（REASON_COST）。
	e1:SetCost(aux.bfgcost)
	e1:SetOperation(c52913738.regop)
	-- 【真实缺陷/YGO400】该纯战阶临时效果的 regcon（第16行）仅限制了 PHASE_MAIN1（屏蔽了主要阶段2），但未校验先攻第1回合及无法进入战斗阶段（EFFECT_CANNOT_BP）的情况，按 OCG 空发裁定不应在这些无法进入战阶的回合发动。正确做法是将 regcon 改为 return Duel.IsAbleToEnterBP()（或直接 SetCondition(aux.bpcon)）。另注：官方 FAQ（cid=8669）仅泛称“自分のメインフェイズにて発動”而未明文区分 MP1/MP2/先攻，ocgcore（processor.cpp:3075-3100）中 SetValue(LOCATION_DECK) 默认 seq=0 即回到卡组最上面，去向正确。
	c:RegisterEffect(e1)
end
-- 墓地效果的发动条件函数：目前仅限定当前阶段为主要阶段1，漏检了先攻第1回合及无法进入战斗阶段的回合（详见第13行）。
function c52913738.regcon(e,tp,eg,ep,ev,re,r,rp)
	-- 仅判断当前是否为主要阶段1，缺少对先攻第1回合及 EFFECT_CANNOT_BP（跳过战阶）的校验；应替换为 Duel.IsAbleToEnterBP() 或使用 aux.bpcon。
	return Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 墓地效果的处理函数：直到回合结束时为自己注册场地持续效果，使自己场上仪式怪兽战斗破坏的怪兽改为回到卡组最上面。
function c52913738.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合自己场上表侧表示存在的仪式怪兽战斗破坏的怪兽不送去墓地回到卡组最上面。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_BATTLE_DESTROY_REDIRECT)
	e1:SetTargetRange(LOCATION_MZONE,0)
	-- 设置战斗破坏去向替换的适用对象为自己怪兽区的仪式怪兽（TYPE_RITUAL）。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_RITUAL))
	e1:SetValue(LOCATION_DECK)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将该战斗破坏重定向至卡组最上面（LOCATION_DECK，seq=0）的场地效果注册到发动方玩家 tp 上，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
end
