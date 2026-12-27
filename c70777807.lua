--キャッスル・オブ・ヴァンパイア
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，从自己的卡组·墓地把1只不死族·暗属性怪兽特殊召唤。那只怪兽从场上离开时这张卡破坏。
-- ②：这张卡的①的效果特殊召唤的怪兽不受暗属性以外的其他怪兽发动的效果影响。
-- ③：表侧表示的这张卡从场上离开的场合发动。自己场上的卡全部破坏，自己受到破坏数量×400伤害。
local s,id,o=GetID()
-- 注册卡片效果：e1为发动时特召不死族·暗属性怪兽并赋予②免疫效果，e2为绑定的怪兽离场时自毁的永续辅助效果，e3为表侧离场时破坏自己场上全部卡并受到伤害的必发诱发效果，e4为标记自身仍在魔陷区表侧生效的辅助效果
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，从自己的卡组·墓地把1只不死族·暗属性怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 那只怪兽从场上离开时这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCondition(s.descon)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ③：表侧表示的这张卡从场上离开的场合发动。自己场上的卡全部破坏，自己受到破坏数量×400伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"受到伤害"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(s.descon2)
	e3:SetTarget(s.destg2)
	e3:SetOperation(s.desop2)
	c:RegisterEffect(e3)
	-- 标记这张卡在魔法与陷阱区域表侧表示存在，供②的免疫效果条件检查（确认该卡未离开或未被无效离场）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(id)
	e4:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e4)
end
-- 过滤函数：筛选种族为不死族、属性为暗属性且可以被当前效果特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果e1的发动条件与对象处理函数：检查自己主要怪兽区是否有空位且卡组·墓地存在可特殊召唤的不死族·暗属性怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组·墓地是否存在至少1张满足spfilter条件（不死族·暗属性且可特召）的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己卡组·墓地特殊召唤1只怪兽（不取对象）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果e1的处理函数：再次确认空位后从卡组·墓地选1只不死族·暗属性怪兽（受王家长眠之谷影响过滤）特殊召唤；若成功且自身仍在连锁中且怪兽表侧表示，则建立持续对象关系并赋予②的效果免疫
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若处理时自己主要怪兽区已无空位，则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组·墓地选择1张满足spfilter且不受王家长眠之谷限制的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		-- 将该怪兽表侧表示特殊召唤到自己场上，并判断是否特殊召唤成功
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
			and c:IsRelateToChain() and tc:IsFaceup() then
			c:SetCardTarget(tc)
			-- ②：这张卡的①的效果特殊召唤的怪兽不受暗属性以外的其他怪兽发动的效果影响。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_IMMUNE_EFFECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCondition(s.efcon)
			e1:SetValue(s.efilter)
			e1:SetLabel(c:GetFieldID())
			e1:SetLabelObject(c)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
-- 效果e2的触发条件：取得通过SetCardTarget绑定的怪兽tc，检查离场事件卡片组eg是否包含该怪兽
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 效果e2的处理函数：将这张卡破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果破坏原因将自身（吸血鬼魔城）破坏
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- 效果免疫的适用条件：确认作为LabelObject记录的吸血鬼魔城仍具有标记效果id（仍在魔陷区表侧存在）且FieldID与记录一致（未离场重置）
function s.efcon(e,tp,eg,ep,ev,re,r,rp)
	local fc=e:GetLabelObject()
	return fc:IsHasEffect(id) and fc:GetFieldID()==e:GetLabel()
end
-- 免疫过滤函数efilter：仅对其他怪兽发动的效果判定是否免疫，优先从当前连锁信息读取发动时的属性，找不到则回退检查当前处理卡属性；注意存在多属性漏判缺陷（详见第91行）
function s.efilter(e,te)
	local tc=te:GetOwner()
	if not tc or tc==e:GetHandler() or not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then return false end
	-- 获取当前正在处理的连锁序号总数
	local ct=Duel.GetCurrentChain()
	for i=1,ct do
		-- 依次读取第i连锁的效果与发动时的怪兽属性（CHAININFO_TRIGGERING_ATTRIBUTE）
		local ce,attr=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_ATTRIBUTE)
		if ce==te then return attr and attr&ATTRIBUTE_DARK==0 end
	end
	-- [真实缺陷/YGO392] 卡文为「暗属性以外的其他怪兽发动的效果」，此处回退分支使用了 not te:GetHandler():IsAttribute(ATTRIBUTE_DARK)，面对同时含暗属性及其他属性的多属性怪兽会返回false而漏判（官方FAQ fid=23509：含该属性的多属性怪兽同时视作该属性以外）；此外第89行 attr&ATTRIBUTE_DARK==0 存在同样多属性漏判问题。应改用 :IsNonAttribute(ATTRIBUTE_DARK) 或 :IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_DARK)（第89行应改为 attr&(ATTRIBUTE_ALL-ATTRIBUTE_DARK)~=0）
	return not te:GetHandler():IsAttribute(ATTRIBUTE_DARK)
end
-- 效果e3的触发条件：检查这张卡离场前的表示形式是否为表侧表示
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP)
end
-- 效果e3的对象与操作信息函数：必发效果始终可发动，获取自己场上全部卡并在数量大于0时设置破坏与伤害的操作信息
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己场上的全部卡片组
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,0,nil)
	if sg:GetCount()>0 then
		-- 设置操作信息：预计破坏自己场上的全部卡sg
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
		-- 设置操作信息：预计对自己造成sg数量×400的效果伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,sg:GetCount()*400)
	end
end
-- 效果e3的处理函数：破坏自己场上全部卡，并根据实际破坏数量对自己造成×400的效果伤害
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上的全部卡片组
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,0,nil)
	-- 以效果破坏原因破坏g中的全部卡，并将实际破坏数量存入dam
	local dam=Duel.Destroy(g,REASON_EFFECT)
	if dam>0 then
		-- 若实际破坏数量大于0，则以效果伤害原因对自己造成dam×400的伤害
		Duel.Damage(tp,dam*400,REASON_EFFECT)
	end
end
