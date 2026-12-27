--邪炎帝王テスタロス
-- 效果：
-- 这张卡可以把对方场上1只怪兽和上级召唤的1只自己怪兽解放作上级召唤。
-- ①：这张卡上级召唤的场合才能发动。对方手卡随机1张除外，给与对方1000伤害。把上级召唤的8星以上的怪兽解放让这张卡上级召唤的场合，可以再让以下效果适用。
-- ●场上1张卡除外，那张卡是炎·暗属性怪兽卡的场合，给与对方那个原本等级×200伤害。
local s,id,o=GetID()
-- 初始化卡片效果：注册替代上级召唤规则e1、替代盖放规则e2、解放素材检查e3以及上级召唤成功时的诱发选发效果e4
function s.initial_effect(c)
	-- 这张卡可以把对方场上1只怪兽和上级召唤的1只自己怪兽解放作上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"把对方场上1只怪兽和上级召唤的1只自己怪兽解放作上级召唤"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	-- [YGO302冗余范围设置] e1为EFFECT_TYPE_SINGLE但未设置EFFECT_FLAG_SINGLE_RANGE，ocgcore effect::is_available()仅在存在EFFECT_FLAG_SINGLE_RANGE时才检查in_range，因此SetRange(LOCATION_HAND)实际不生效；因EFFECT_SUMMON_PROC/EFFECT_SET_PROC仅在从手卡进行通常召唤/盖放流程中被调用，实战无玩法缺陷，该SetRange属于冗余代码可移除
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(s.otcon)
	e1:SetOperation(s.otop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_PROC)
	c:RegisterEffect(e2)
	-- 检查上级召唤的解放素材中是否包含上级召唤的8星以上怪兽，并把结果记入Label
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetValue(s.mchk)
	c:RegisterEffect(e3)
	-- ①：这张卡上级召唤的场合才能发动。对方手卡随机1张除外，给与对方1000伤害。把上级召唤的8星以上的怪兽解放让这张卡上级召唤的场合，可以再让以下效果适用。●场上1张卡除外，那张卡是炎·暗属性怪兽卡的场合，给与对方那个原本等级×200伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetLabelObject(e3)
	e4:SetCondition(s.rmcon)
	e4:SetTarget(s.rmtg)
	e4:SetOperation(s.rmop)
	c:RegisterEffect(e4)
end
-- 我方解放素材筛选函数：要求为自己控制且通过上级召唤（SUMMON_TYPE_ADVANCE）出场的怪兽
function s.tfilter(c,tp)
	return c:IsSummonType(SUMMON_TYPE_ADVANCE) and c:IsControler(tp)
end
-- 解放素材组合校验函数：要求2只解放怪兽中分别包含1只自己上级召唤怪兽和1只对方怪兽，且解放后自己怪兽区有空位
function s.tcheck(g,tp)
	return g:IsExists(s.tfilter,1,nil,tp) and g:IsExists(Card.IsControler,1,nil,1-tp)
		-- 检查解放该2只怪兽g后自己怪兽区至少有1个可用空位
		and Duel.GetMZoneCount(tp,g)>0
end
-- 特殊上级召唤规则的条件函数：确认自身7星以上、所需最小解放数<=2，且双方场上存在满足s.tcheck的2只可解放怪兽
function s.otcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区中可为通常召唤解放（REASON_SUMMON）的全部怪兽组
	local g=Duel.GetMatchingGroup(Card.IsReleasable,tp,LOCATION_MZONE,LOCATION_MZONE,nil,REASON_SUMMON)
	return c:IsLevelAbove(7) and minc<=2 and g:CheckSubGroup(s.tcheck,2,2,tp)
end
-- 特殊上级召唤规则的操作函数：让玩家从双方场上按s.tcheck选出2只怪兽设置为上级召唤素材并解放
function s.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方怪兽区中可为通常召唤解放的全部怪兽组
	local g=Duel.GetMatchingGroup(Card.IsReleasable,tp,LOCATION_MZONE,LOCATION_MZONE,nil,REASON_SUMMON)
	-- 向玩家发送提示消息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local sg=g:SelectSubGroup(tp,s.tcheck,false,2,2,tp)
	c:SetMaterial(sg)
	-- 将选中的2只解放素材以REASON_MATERIAL+REASON_SUMMON原因解放
	Duel.Release(sg,REASON_MATERIAL+REASON_SUMMON)
end
-- 追加效果素材筛选函数：筛选原本等级8星以上且本身是上级召唤出场的怪兽
function s.mfilter(c)
	return c:IsLevelAbove(8) and c:IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 解放素材检查函数：若本次上级召唤的解放素材中存在满足s.mfilter的怪兽则置Label为1，否则为0
function s.mchk(e,c)
	if c:GetMaterial():IsExists(s.mfilter,1,nil) then
		e:SetLabel(1)
	else e:SetLabel(0) end
end
-- 效果①的发动条件函数：仅当本卡是以「上级召唤」（SUMMON_TYPE_ADVANCE）方式召唤成功时才可发动
function s.rmcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 效果①的发动检测函数：确认对方手卡至少有1张可除外卡片，同步e3的素材检查标记并登记除外与1000伤害操作信息
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡中是否存在至少1张可被除外的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil) end
	e:SetLabel(e:GetLabelObject():GetLabel())
	-- 获取对方手卡中全部可被除外的卡组
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_HAND,nil)
	-- 登记效果信息：涉及从对方手卡除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	-- 登记效果信息：涉及给与对方1000点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
-- 效果①的处理函数：随机除外对方1张手卡并造成1000伤害，若满足追加条件且玩家选择适用则再除外场上1张卡，若为炎/暗属性怪兽卡则追加原本等级×200伤害
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 从对方手卡中可被除外的卡里随机选择1张
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_HAND,nil):RandomSelect(tp,1)
	-- 成功表侧除外对方1张手卡且成功给与对方1000点效果伤害后，才继续判定追加效果
	if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 and Duel.Damage(1-tp,1000,REASON_EFFECT)>0 then
		-- 获取双方场上全部可被除外的卡组
		local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		-- 若素材标记Label>0、场上存在可除外卡，且玩家选择「是」适用追加效果
		if e:GetLabel()>0 and #rg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否再把场上1张卡除外？"
			-- 向玩家发送提示消息：请选择要除外的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local rc=rg:Select(tp,1,1,nil):GetFirst()
			-- 插入BreakEffect，使追加的场上除外与前面的手卡除外及烧血视为不同时处理
			Duel.BreakEffect()
			-- 将选中的场上卡片以表侧表示、REASON_EFFECT原因除外
			if Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)>0
				and rc:IsAttribute(ATTRIBUTE_DARK+ATTRIBUTE_FIRE)
				and rc:GetOriginalType()&TYPE_MONSTER>0
				and rc:GetOriginalLevel()>0 then
				-- 若被除外的卡是炎/暗属性、原本为怪兽卡且原本等级大于0，则给与对方其原本等级×200的效果伤害
				Duel.Damage(1-tp,rc:GetOriginalLevel()*200,REASON_EFFECT)
			end
		end
	end
end
