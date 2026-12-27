--パルマ・ライゼオル
-- 效果：
-- 这张卡不能通常召唤。从自己的手卡·墓地让1只「雷火沸动」怪兽回到卡组·额外卡组的场合可以特殊召唤。
-- ①：只要这张卡在怪兽区域存在，自己不是4阶超量怪兽不能从额外卡组特殊召唤。
-- ②：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时才能发动。从手卡·卡组把1只4星怪兽送去墓地，这张卡的攻击力直到战斗阶段结束时上升那个攻击力数值。
local s,id,o=GetID()
-- 初始化卡片效果：设置复苏限制，并依次注册手卡固有特殊召唤手续 e1（缺 EFFECT_FLAG_CANNOT_DISABLE）、场上额外卡组特召限制 e2，以及伤害计算时送墓升攻效果 e3（缺 RESET_DISABLE）
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。从自己的手卡·墓地让1只「雷火沸动」怪兽回到卡组·额外卡组的场合可以特殊召唤。（固有特殊召唤手续，但第14行漏写 EFFECT_FLAG_CANNOT_DISABLE，属真实缺陷）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	-- [真实缺陷/YGO313] 带 EnableReviveLimit 的固有特殊召唤手续缺少 EFFECT_FLAG_CANNOT_DISABLE；官方 FAQ 明确该特殊召唤手順不作为效果处理，但据 ocgcore card.cpp:2531-2532，仅当 EFFECT_SPSUMMON_PROC 同时具有 EFFECT_FLAG_CANNOT_DISABLE 与 EFFECT_FLAG_UNCOPYABLE 时才会清空 spsummon.reason_effect（否则引擎误判为效果特召），且据 effect.cpp:117-118，缺失该标志还会导致卡片处于 STATUS_DISABLED 时该手续被错误禁用。应改为 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在怪兽区域存在，自己不是4阶超量怪兽不能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	c:RegisterEffect(e2)
	-- ②：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时才能发动。从手卡·卡组把1只4星怪兽送去墓地，这张卡的攻击力直到战斗阶段结束时上升那个攻击力数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"上升攻击力"
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end
-- 特殊召唤手续的代价过滤函数：检查卡片是否能作为代价返回卡组或额外卡组，且字段包含「雷火沸动」（0x1be）并属于怪兽卡
function s.cfilter(c,tp)
	return (c:IsAbleToDeckAsCost() or c:IsAbleToExtraAsCost()) and c:IsSetCard(0x1be) and c:IsType(TYPE_MONSTER)
end
-- 特殊召唤手续的可行性检查函数：确认自己主要怪兽区有空位，且手卡或墓地存在至少 1 只非本卡自身的满足 cfilter 的怪兽
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己主要怪兽区至少有 1 个空位，且手卡·墓地存在可返回卡组/额外卡组的其他「雷火沸动」怪兽
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,e:GetHandler(),tp)
end
-- 特殊召唤手续的选择目标函数：从手卡·墓地筛选可选怪兽并供玩家单选或取消（SelectUnselect），将选中的怪兽暂存于 LabelObject
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取手卡和墓地中除本卡自身外所有满足 cfilter 的「雷火沸动」怪兽组
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,e:GetHandler(),tp)
	-- 向玩家发送“请选择要返回卡组的卡”的界面提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：根据所选怪兽所在位置分别展示给对方（手卡）或提示选择（墓地），并以 REASON_SPSUMMON 将其返回卡组洗切或返回额外卡组
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local dc=e:GetLabelObject()
	if dc:IsLocation(LOCATION_HAND) then
		-- 若所选怪兽来自手卡，则向对方玩家确认展示该卡
		Duel.ConfirmCards(1-tp,dc)
	end
	if dc:IsLocation(LOCATION_GRAVE) then
		-- 若所选怪兽来自墓地，则播放该卡被选中的提示动画
		Duel.HintSelection(Group.FromCards(dc))
	end
	-- 以特殊召唤手续原因（REASON_SPSUMMON）将所选怪兽送回卡组（洗牌）或额外卡组
	Duel.SendtoDeck(dc,nil,SEQ_DECKSHUFFLE,REASON_SPSUMMON)
end
-- ①效果的限制判定函数：拦截从额外卡组特殊召唤且非 4 阶超量怪兽的怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not (c:IsType(TYPE_XYZ) and c:IsRank(4)) and c:IsLocation(LOCATION_EXTRA)
end
-- ②效果的发动条件函数：仅当本卡存在战斗对象（即与对方怪兽战斗）时满足发动条件
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetBattleTarget()
end
-- ②效果的送墓过滤函数：检查卡片是否为 4 星怪兽、攻击力不为 0 且可以被送去墓地（官方 FAQ 规定不能送墓攻击力 0 或 ? 的怪兽）
function s.tgfilter(c)
	return c:IsLevel(4) and not c:IsAttack(0) and c:IsAbleToGrave()
end
-- ②效果的目标检查与操作信息：检查手卡·卡组存在满足条件的 4 星怪兽，并声明可能从手卡·卡组送去墓地的操作信息
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动前确认自己的手卡或卡组中存在至少 1 只符合 tgfilter 的 4 星怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：预计从自己手卡·卡组把 1 张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ②效果的处理函数：从手卡·卡组选 1 只符合条件的 4 星怪兽送去墓地，成功后若本卡仍在战斗中且表侧表示，则使其攻击力直到战斗阶段结束上升该怪兽攻击力数值（注意第91行缺 RESET_DISABLE，属真实缺陷）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送“请选择要送去墓地的卡”的界面提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡·卡组中选择 1 只满足 tgfilter 的 4 星怪兽
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	local c=e:GetHandler()
	local tc=g:GetFirst()
	-- 检查所选怪兽是否确实被效果送去墓地且当前位置在墓地
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE)
		and c:IsRelateToBattle() and c:IsFaceup() then
		local atk=tc:GetAttack()
		-- 这张卡的攻击力直到战斗阶段结束时上升那个攻击力数值。（赋予自身单卡加攻效果；因第91行缺 RESET_DISABLE 存在临时无效解除后错误回弹的缺陷）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		-- [真实缺陷/YGO401] 仅作用于自身的攻击力上升效果未在 SetReset 中包含 RESET_DISABLE；按官方 OCG FAQ 18191，自身效果赋予自身的攻守变化在被无效后应永久重置（例如同战斗阶段内技能抽取适用后离场），且据 ocgcore card.cpp:1750 与 effect.cpp:635-638，仅当包含 RESET_DISABLE 时才会在无效时重置该效果，缺失会导致无效结束后同一战斗阶段内攻击力错误回弹。应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_BATTLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
	end
end
