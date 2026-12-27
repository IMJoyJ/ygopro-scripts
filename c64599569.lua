--キメラテック・オーバー・ドラゴン
-- 效果：
-- 「电子龙」＋机械族怪兽1只以上
-- 这张卡不用融合召唤不能特殊召唤。
-- ①：这张卡融合召唤的场合发动。自己场上的其他卡全部送去墓地。
-- ②：这张卡的原本的攻击力·守备力变成作为这张卡的融合素材的怪兽数量×800。
-- ③：这张卡在同1次的战斗阶段中可以向怪兽作出最多有作为这张卡的融合素材的怪兽数量的攻击。
function c64599569.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：以「电子龙」(70095154)＋机械族怪兽 1～127 只作为融合素材（对应卡文「『电子龙』＋机械族怪兽1只以上」）。
	aux.AddFusionProcCodeFunRep(c,70095154,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),1,127,true,true)
	-- 这张卡不用融合召唤不能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为 aux.fuslimit，即仅允许融合召唤（SUMMON_TYPE_FUSION）。
	e2:SetValue(aux.fuslimit)
	c:RegisterEffect(e2)
	-- ②：这张卡的原本的攻击力·守备力变成作为这张卡的融合素材的怪兽数量×800。③：这张卡在同1次的战斗阶段中可以向怪兽作出最多有作为这张卡的融合素材的怪兽数量的攻击。（以不入连锁的永续触发效果 e3 在融合召唤成功时写入属性变更）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(c64599569.sumcon)
	e3:SetOperation(c64599569.sucop)
	c:RegisterEffect(e3)
	-- ①：这张卡融合召唤的场合发动。自己场上的其他卡全部送去墓地。（注：e4 漏写 SetCategory(CATEGORY_TOGRAVE)，见 id=12）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetCondition(c64599569.sumcon)
	e4:SetOperation(c64599569.tgop)
	c:RegisterEffect(e4)
end
c64599569.material_setcode=0x1093
-- 遗留辅助函数：检查融合素材组中是否存在卡名为「电子龙」(70095154) 的卡（当前脚本使用 AddFusionProcCodeFunRep，该函数未被 initial_effect 调用）。
function c64599569.cyber_fusion_check(tp,sg,fc)
	return sg:IsExists(Card.IsFusionCode,1,nil,70095154)
end
-- 发动条件函数：判断自身是否以融合召唤（SUMMON_TYPE_FUSION）方式特殊召唤成功。
function c64599569.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 效果 e3 的处理（Operation）函数：在自身融合召唤成功时，根据融合素材数量注册原本攻击力/守备力（素材数×800）以及对怪兽额外攻击次数（素材数-1）。
function c64599569.sucop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ②：这张卡的原本的攻击力·守备力变成作为这张卡的融合素材的怪兽数量×800。（注册 EFFECT_SET_BASE_ATTACK 并克隆出 EFFECT_SET_BASE_DEFENSE）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK)
	e1:SetValue(c:GetMaterialCount()*800)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_BASE_DEFENSE)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	e3:SetValue(c:GetMaterialCount()-1)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e3)
end
-- 效果 e4 的处理（Operation）函数：获取自己场上除自身（若仍与效果有联系）外的所有卡并全部以效果原因送去墓地。
function c64599569.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上（LOCATION_ONFIELD）除与本效果仍有联系的自身（aux.ExceptThisCard(e)）之外的全部卡片组。
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,0,aux.ExceptThisCard(e))
	-- 将获取到的己方场上其他卡全部以效果原因送去墓地；[Warning / YGO402] 真实脚本缺陷：必发诱发效果 e4（EFFECT_TYPE_TRIGGER_F）仅执行送墓操作，却未调用 e4:SetCategory(CATEGORY_TOGRAVE)（也未设置 SetTarget/SetOperationInfo），导致依赖效果分类判断的卡片或引擎检查无法正确识别该效果属于送墓效果。
	Duel.SendtoGrave(g,REASON_EFFECT)
end
