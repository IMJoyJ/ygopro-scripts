--シャイニング・ドロー
-- 效果：
-- ①：自己抽卡阶段通过把通常抽卡的这张卡持续公开，那个回合的主要阶段1，可以以自己场上1只「希望皇 霍普」超量怪兽为对象，从以下效果选择1个发动。
-- ●从卡组·额外卡组选卡名不同的「异热同心武器」怪兽任意数量当作装备卡使用给作为对象的怪兽装备。
-- ●和作为对象的自己怪兽卡名不同的1只「希望皇 霍普」超量怪兽在那只怪兽上面重叠当作超量召唤从额外卡组特殊召唤。
function c35906693.initial_effect(c)
	-- ①：自己抽卡阶段通过把通常抽卡的这张卡持续公开（此处登记抽卡事件监听器e1，符合条件时询问是否持续公开并登记标记）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_DRAW)
	e1:SetCondition(c35906693.regcon)
	e1:SetOperation(c35906693.regop)
	c:RegisterEffect(e1)
	-- 那个回合的主要阶段1，可以以自己场上1只「希望皇 霍普」超量怪兽为对象，从以下效果选择1个发动。●从卡组·额外卡组选卡名不同的「异热同心武器」怪兽任意数量当作装备卡使用给作为对象的怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(35906693,1))  --"装备"
	-- 【脚本缺陷/YGO402】分类声明错误：e2为装备分支（eqtg/eqop不执行任何特殊召唤），却错误设置了CATEGORY_SPECIAL_SUMMON（克隆给e3时亦继承）。实战中会导致依赖SetCategory判定特殊召唤的效果误响应装备分支；正确做法应将e2改为CATEGORY_EQUIP（或移除），仅在e3上单独SetCategory(CATEGORY_SPECIAL_SUMMON)。
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c35906693.condition)
	e2:SetCost(c35906693.cost)
	e2:SetTarget(c35906693.eqtg)
	e2:SetOperation(c35906693.eqop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(35906693,2))  --"超量召唤"
	e3:SetTarget(c35906693.sptg)
	e3:SetOperation(c35906693.spop)
	c:RegisterEffect(e3)
end
-- 判断是否满足持续公开「闪光抽卡」的登记条件（e1的Condition）
function c35906693.regcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认本回合尚未登记过闪光抽卡标记、当前为抽卡阶段且这张卡是因为规则（通常抽卡）被抽上手卡
	return Duel.GetFlagEffect(tp,35906693)==0 and Duel.GetCurrentPhase()==PHASE_DRAW and c:IsReason(REASON_RULE)
end
-- 执行公开询问与标记登记操作（e1的Operation）
function c35906693.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 弹出提示询问玩家是否持续公开「闪光抽卡」
	if Duel.SelectYesNo(tp,aux.Stringid(35906693,0)) then  --"是否要持续公开「闪光抽卡」？"
		-- 通过把通常抽卡的这张卡持续公开（赋予自身持续至主要阶段1结束或离场重置的公开效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_PUBLIC)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_MAIN1)
		c:RegisterEffect(e1)
		c:RegisterFlagEffect(35906693,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_MAIN1,EFFECT_FLAG_CLIENT_HINT,1,0,66)
	end
end
-- 判断卡片发动时机条件（e2/e3的Condition）
function c35906693.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 限定只能在主要阶段1发动
	return Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 检查发动条件代价：本卡必须带有先前抽卡阶段公开时登记的35906693标记
function c35906693.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(35906693)~=0 end
end
-- 对象过滤器：筛选表侧表示的「希望皇 霍普」超量怪兽
function c35906693.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x107f) and c:IsType(TYPE_XYZ)
end
-- 装备卡过滤器：筛选「异热同心武器」怪兽，且需满足场上唯一性检查与未被禁止
function c35906693.eqfilter(c,tp)
	return c:IsSetCard(0x107e) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- 装备分支（e2）的对象检查与选择函数
function c35906693.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c35906693.tgfilter(chkc) end
	-- 检查自己怪兽区是否存在可成为对象的「希望皇 霍普」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c35906693.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己魔法与陷阱区至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查卡组或额外卡组中至少存在1张可装备的「异热同心武器」怪兽
		and Duel.IsExistingMatchingCard(c35906693.eqfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,tp) end
	-- 向自己发送选择表侧表示卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择自己场上1只「希望皇 霍普」超量怪兽作为效果对象
	Duel.SelectTarget(tp,c35906693.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 装备分支（e2）的效果处理函数：按空位数从卡组·额外卡组选取卡名不同的「异热同心武器」怪兽并逐一装备给对象怪兽
function c35906693.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔法与陷阱区当前可用空位数，作为最多可装备数量
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if ft<=0 or tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	-- 向自己发送选择要装备卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从卡组与额外卡组收集所有符合条件的「异热同心武器」怪兽
	local g=Duel.GetMatchingGroup(c35906693.eqfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil,tp)
	-- 让玩家从中选择1至空位数张卡名互不相同的「异热同心武器」怪兽
	local sg=g:SelectSubGroup(tp,aux.dncheck,false,1,ft)
	if not sg then return end
	local ec=sg:GetFirst()
	while ec do
		-- 将选中的「异热同心武器」怪兽以分步模式（is_step=true）表侧装备给对象怪兽
		Duel.Equip(tp,ec,tc,true,true)
		-- 当作装备卡使用给作为对象的怪兽装备。（注册装备限制效果，限定只能装备给该对象怪兽）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c35906693.eqlimit)
		e1:SetLabelObject(tc)
		ec:RegisterEffect(e1)
		ec=sg:GetNext()
	end
	-- 完成分步装备并统一触发装备相关时点
	Duel.EquipComplete()
end
-- 装备限制判定函数：仅当目标卡等于e:GetLabelObject()记录的对象怪兽时合法
function c35906693.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 超量召唤分支（e3）的对象过滤器：检查表侧「希望皇 霍普」超量怪兽及额外卡组中可叠放的特召候选与必须作为超量素材的限制
function c35906693.filter1(c,e,tp)
	return c35906693.tgfilter(c)
		-- 确认额外卡组存在可叠放特殊召唤的卡名不同的「希望皇 霍普」超量怪兽
		and Duel.IsExistingMatchingCard(c35906693.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
		-- 检查对象怪兽是否满足“必须成为超量素材”的效果限制
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
end
-- 额外卡组超量怪兽过滤器：卡名不同的「希望皇 霍普」超量怪兽，可被mc叠放为素材且满足特召与额外怪兽区空位条件
function c35906693.filter2(c,e,tp,mc)
	return c:IsSetCard(0x107f) and c:IsType(TYPE_XYZ) and not c:IsCode(mc:GetCode()) and mc:IsCanBeXyzMaterial(c)
		-- 检查候选怪兽能否以超量召唤方式特殊召唤且其额外怪兽区格子足够
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 超量召唤分支（e3）的对象检查、选择及操作信息设置函数
function c35906693.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c35906693.filter1(chkc,e,tp) end
	-- 检查自己场上是否存在符合filter1条件的「希望皇 霍普」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c35906693.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己发送选择效果对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己场上1只符合条件的「希望皇 霍普」超量怪兽作为对象
	Duel.SelectTarget(tp,c35906693.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 超量召唤分支（e3）的效果处理函数：转移原有超量素材后将对象怪兽重叠为素材并当作超量召唤从额外卡组特殊召唤所选怪兽
function c35906693.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 处理时再次检查必须作为超量素材的限制，不满足则终止处理
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) then return end
	-- 向自己发送选择要特殊召唤卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从额外卡组选择1只满足条件的「希望皇 霍普」超量怪兽
	local g=Duel.SelectMatchingCard(tp,c35906693.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc)
	local sc=g:GetFirst()
	if sc then
		local mg=tc:GetOverlayGroup()
		if mg:GetCount()~=0 then
			-- 若对象怪兽原本持有超量素材，先将这些素材转移叠放到新超量怪兽下方
			Duel.Overlay(sc,mg)
		end
		sc:SetMaterial(Group.FromCards(tc))
		-- 将对象怪兽本身叠放为新超量怪兽的超量素材
		Duel.Overlay(sc,Group.FromCards(tc))
		-- 将选中的「希望皇 霍普」超量怪兽以超量召唤方式表侧特殊召唤到自己场上
		Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	end
end
