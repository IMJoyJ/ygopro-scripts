--お代狸様の代算様
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，这张卡不能解放。
-- ②：只要这张卡在怪兽区域存在，自己把怪兽仪式召唤的场合，自己的额外卡组1只怪兽也能作为解放的代替而送去墓地。
local s,id,o=GetID()
-- 初始化卡片效果：注册①不能解放与②额外卡组代替仪式素材效果，并通过全局一次性覆写aux.RitualCheckGreater/Equal与Duel.ReleaseRitualMaterial实现次数消耗与单只限制（对应卡文注：暂时无法正常使用）
function s.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，这张卡不能解放。（e1禁止作为上级召唤祭品，克隆的e2禁止作为非上级召唤祭品）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UNRELEASABLE_SUM)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：只要这张卡在怪兽区域存在，自己把怪兽仪式召唤的场合，自己的额外卡组1只怪兽也能作为解放的代替而送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_EXTRA_RITUAL_MATERIAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetTargetRange(LOCATION_EXTRA,0)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- 检查是否已挂载过仪式素材覆写标记，确保全局只覆写一次；非脚本未定义错误，aux.rit_mat_hack_check为脚本在下一行动态写入aux表的自定义标记（LUA102属静态分析误报）
	if not aux.rit_mat_hack_check then
		-- 将自定义全局初始化标记置为true，避免重复注册时多次嵌套覆写
		aux.rit_mat_hack_check=true
		-- 在aux表动态定义辅助过滤函数，判定卡片是否位于额外卡组且受控制者仍有可用次数的EFFECT_EXTRA_RITUAL_MATERIAL效果影响
		function aux.rit_mat_hack_exmat_filter(tc)
			return tc:IsHasEffect(EFFECT_EXTRA_RITUAL_MATERIAL,tc:GetControler()) and tc:IsLocation(LOCATION_EXTRA)
		end
		-- 覆写全局aux.RitualCheckGreater，在原有“等级合计大于等于目标等级”判定前追加额外卡组代替素材数量限制
		function aux.RitualCheckGreater(g,rc,lv)
			-- 限制仪式素材组中最多只能包含1只受额外卡组代替效果影响的怪兽；aux.rit_mat_hack_exmat_filter为第31行脚本动态定义函数，LUA102属静态分析误报
			if g:FilterCount(aux.rit_mat_hack_exmat_filter,nil)>1 then return false end
			-- 将当前素材组设为已选择卡片，供CheckWithSumGreater进行子集求和校验
			Duel.SetSelectedCard(g)
			return g:CheckWithSumGreater(Card.GetRitualLevel,lv,rc)
		end
		-- 覆写全局aux.RitualCheckEqual，在原有“等级合计刚好等于目标等级”判定前追加额外卡组代替素材数量限制
		function aux.RitualCheckEqual(g,rc,lv)
			-- 限制仪式素材组中最多只能包含1只受额外卡组代替效果影响的怪兽；aux.rit_mat_hack_exmat_filter为第31行脚本动态定义函数，LUA102属静态分析误报
			if g:FilterCount(aux.rit_mat_hack_exmat_filter,nil)>1 then return false end
			return g:CheckWithSumEqual(Card.GetRitualLevel,lv,#g,#g,rc)
		end
		-- 将原版Duel.ReleaseRitualMaterial保存至全局变量_ReleaseRitualMaterial（临时全局hook写法，注：非所有仪式卡都经过aux.RitualCheckGreater/Equal）
		_ReleaseRitualMaterial=Duel.ReleaseRitualMaterial
		-- 覆写全局Duel.ReleaseRitualMaterial，在执行原解放流程前查找并消耗额外卡组代替素材效果的一回合一次使用次数
		function Duel.ReleaseRitualMaterial(mat)
			-- 从本次仪式素材组中筛选第一张符合额外卡组代替条件的怪兽以获取其效果并调用UseCountLimit；aux.rit_mat_hack_exmat_filter为第31行脚本动态定义函数，LUA102属静态分析误报
			local tc=mat:Filter(aux.rit_mat_hack_exmat_filter,nil):GetFirst()
			if tc then
				local te=tc:IsHasEffect(EFFECT_EXTRA_RITUAL_MATERIAL,tc:GetControler())
				te:UseCountLimit(tc:GetControler())
			end
			return _ReleaseRitualMaterial(mat)
		end
	end
end
