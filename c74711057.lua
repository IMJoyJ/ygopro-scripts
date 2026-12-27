--E・HERO ジ・アース
-- 效果：
-- 「元素英雄 海洋侠」＋「元素英雄 森林侠」
-- 这张卡不用融合召唤不能特殊召唤。
-- ①：把这张卡以外的自己场上1只表侧表示的「元素英雄」怪兽解放才能发动。这张卡的攻击力直到回合结束时上升解放的怪兽的攻击力数值。
function c74711057.initial_effect(c)
	c:EnableReviveLimit()
	-- 为自身添加融合召唤手续：指定融合素材为「元素英雄 海洋侠」（37195861）与「元素英雄 森林侠」（75434695），允许使用融合替代素材，允许被简易融合等特殊处理。
	aux.AddFusionProcCode2(c,37195861,75434695,true,true)
	-- ①：把这张卡以外的自己场上1只表侧表示的「元素英雄」怪兽解放才能发动。这张卡的攻击力直到回合结束时上升解放的怪兽的攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(74711057,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c74711057.atkcost)
	e1:SetOperation(c74711057.atkop)
	c:RegisterEffect(e1)
	-- 这张卡不用融合召唤不能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设定特殊召唤条件校验函数为 aux.fuslimit，限制仅可通过融合召唤（SUMMON_TYPE_FUSION）特殊召唤。
	e2:SetValue(aux.fuslimit)
	c:RegisterEffect(e2)
end
c74711057.material_setcode=0x8
-- ①效果发动代价函数：检查并从己方场上解放自身以外1只「元素英雄」怪兽，将其当前攻击力存入 Label。[附带真实缺陷] 过滤函数仅传 Card.IsSetCard 而未限制 Card.IsFaceup（且 ocgcore 的 get_release_list 与 is_set_card/get_code 均不校验表侧表示），导致自己场上里侧表示的「元素英雄」怪兽也会被错误允许作为代价解放，与卡文「1只表侧表示的『元素英雄』怪兽」不符。
function c74711057.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方场上除自身外是否存在至少1只字段为 0x3008（「元素英雄」）的可解放怪兽。[真实缺陷] 缺少 Card.IsFaceup 表侧表示判断，里侧表示的「元素英雄」怪兽也会被错误计入合法代价。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,e:GetHandler(),0x3008) end
	-- 让己方从己方场上除自身外选择1只字段为 0x3008（「元素英雄」）的怪兽准备解放。[真实缺陷] 缺少 Card.IsFaceup 过滤，里侧「元素英雄」怪兽也可被误选。
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,e:GetHandler(),0x3008)
	e:SetLabel(g:GetFirst():GetAttack())
	-- 将选中的「元素英雄」怪兽作为发动代价解放。
	Duel.Release(g,REASON_COST)
end
-- ①效果处理函数：若自身仍表侧表示且与效果保持联系，则为自身附加直到回合结束时攻击力上升此前记录数值的单卡效果；注意第38行缺失 RESET_DISABLE（真实缺陷，详见第11条）。
function c74711057.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 这张卡的攻击力直到回合结束时上升解放的怪兽的攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(e:GetLabel())
	-- [真实缺陷/YGO401] 第38行 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END) 缺少 +RESET_DISABLE。①效果属于仅作用于自身攻防变化的怪兽起动效果，按官方 OCG FAQ 18191 的一般原则，此类效果在受到无限泡影/效果遮蒙者等临时无效时应失效并恢复原攻，且无效结束后不会再回弹至上升后的数值；缺少 RESET_DISABLE 会导致临时无效结束后攻击力错误回弹。应在 SetReset 中补充 +RESET_DISABLE。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
